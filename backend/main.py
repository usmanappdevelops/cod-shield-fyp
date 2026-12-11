import os
import hashlib
import joblib
import pandas as pd
from dotenv import load_dotenv
from fastapi import FastAPI, Depends, HTTPException, Security, status
from fastapi.security import APIKeyHeader
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session
import google.generativeai as genai

import models
from database import SessionLocal, engine

# 1. Load environment secrets from backend/.env
load_dotenv()

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
API_ACCESS_KEY = os.getenv("API_ACCESS_KEY")

if not GEMINI_API_KEY or not API_ACCESS_KEY:
    raise RuntimeError("GEMINI_API_KEY or API_ACCESS_KEY missing in backend/.env!")

# 2. Configure Google Gemini API
genai.configure(api_key=GEMINI_API_KEY)
gemini_model = genai.GenerativeModel("gemini-3.5-flash-lite")

# 3. Create database tables & load serialized Scikit-Learn model
models.Base.metadata.create_all(bind=engine)
ml_model = joblib.load("cod_model.pkl")

app = FastAPI(title="COD-Shield AI API", version="1.0.0")

# 4. Configure CORS for local Flutter Web & Mobile clients
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost", "http://127.0.0.1"],
    allow_origin_regex=r"http://(localhost|127\.0\.0\.1):\d+",
    allow_credentials=True,
    allow_methods=["GET", "POST"],
    allow_headers=["Content-Type", "X-API-Key"],
)

# 5. API Key Header Security Guard (Phase 1 Access Control)
api_key_header = APIKeyHeader(name="X-API-Key", auto_error=False)

def verify_api_key(api_key: str = Security(api_key_header)):
    if not api_key or api_key != API_ACCESS_KEY:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or missing X-API-Key header",
        )
    return api_key

# 6. Database Session Dependency
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

# 7. Pydantic Request Schema
class OrderData(BaseModel):
    customer_name: str = Field(..., min_length=1, max_length=150)
    total_previous_orders: int = Field(..., ge=0)
    previous_returns: int = Field(..., ge=0)
    order_amount_pkr: int = Field(..., gt=0)
    address_text: str = Field(..., min_length=1)
    address_length_words: int | None = None
    city_tier: int = Field(..., ge=1, le=3)

# In-memory SHA-256 cache for repeated addresses
address_audit_cache: dict[str, bool] = {}

def fallback_address_heuristic(address: str) -> bool:
    words = address.strip().split()
    keywords = ("house", "plot", "street", "gali", "block", "sector", "mohalla", "chak", "kothi", "plaza", "flat", "shop")
    lower_addr = address.lower()
    return len(words) >= 5 and any(k in lower_addr for k in keywords)

def audit_delivery_address(address: str) -> bool:
    normalized = " ".join(address.strip().lower().split())
    addr_hash = hashlib.sha256(normalized.encode("utf-8")).hexdigest()

    if addr_hash in address_audit_cache:
        return address_audit_cache[addr_hash]

    prompt = (
        "You are a Pakistani courier address verification assistant.\n"
        "Evaluate whether the following delivery address contains sufficient detail "
        "(such as house/plot/shop number, street/gali/block, and locality/sector/city) "
        "for a courier rider to locate the premises without calling for basic directions.\n"
        "Note: Roman Urdu terms like Gali, Mohalla, Chak, Kothi, Plaza, and Sector are valid.\n"
        f'Address: "{address.strip()}"\n'
        "Respond with ONLY ONE WORD: YES or NO."
    )

    try:
        response = gemini_model.generate_content(
            prompt,
            generation_config=genai.GenerationConfig(
                temperature=0.0,
                max_output_tokens=5,
            ),
            request_options={"timeout": 5.0},
        )
        verdict = response.text.strip().upper()
        if verdict == "YES":
            result = True
        elif verdict == "NO":
            result = False
        else:
            result = fallback_address_heuristic(address)
    except Exception:
        result = fallback_address_heuristic(address)

    address_audit_cache[addr_hash] = result
    return result

@app.get("/")
def health_check():
    return {"status": "online", "service": "COD-Shield AI API"}

@app.post("/predict-risk", dependencies=[Depends(verify_api_key)])
def predict_risk(order: OrderData, db: Session = Depends(get_db)):
    if order.previous_returns > order.total_previous_orders:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="previous_returns cannot exceed total_previous_orders",
        )

    try:
        # 1. Gemini Address Completeness Audit (PII stripped)
        is_address_complete = audit_delivery_address(order.address_text)

        # 2. Server-side feature computation & ML Risk Prediction
        server_word_count = len(order.address_text.strip().split())
        input_df = pd.DataFrame([{
            "total_previous_orders": order.total_previous_orders,
            "previous_returns": order.previous_returns,
            "order_amount_pkr": order.order_amount_pkr,
            "address_length_words": server_word_count,
            "city_tier": order.city_tier,
        }])

        if hasattr(ml_model, "predict_proba"):
            risk_prob = float(ml_model.predict_proba(input_df)[0][1]) * 100.0
            risk_score = round(risk_prob, 1)
            is_high_risk = risk_score >= 50.0
        else:
            pred = int(ml_model.predict(input_df)[0])
            is_high_risk = bool(pred == 1)
            risk_score = 90.0 if is_high_risk else 10.0

        # 3. Persist Order to PostgreSQL
        db_order = models.Order(
            customer_name=order.customer_name.strip(),
            total_previous_orders=order.total_previous_orders,
            previous_returns=order.previous_returns,
            order_amount_pkr=order.order_amount_pkr,
            address_text=order.address_text.strip(),
            address_length_words=server_word_count,
            city_tier=order.city_tier,
            predicted_risk_score=risk_score,
            is_high_risk=is_high_risk,
            is_address_complete=is_address_complete,
        )
        db.add(db_order)
        db.commit()
        db.refresh(db_order)

        return {
            "status": "success",
            "order_id": db_order.id,
            "predicted_risk_score": risk_score,
            "is_high_risk": is_high_risk,
            "is_address_complete": is_address_complete,
            "message": "Risk AI and Gemini Audit completed and saved!",
        }

    except HTTPException:
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Prediction pipeline error: {str(e)}",
        )
