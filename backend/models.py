from sqlalchemy import Column, Integer, String, Float, Boolean, ForeignKey
from database import Base

class Order(Base):
    __tablename__ = "orders"

    id = Column(Integer, primary_key=True, index=True)
    customer_name = Column(String, index=True)
    total_previous_orders = Column(Integer, default=0)
    previous_returns = Column(Integer, default=0)
    order_amount_pkr = Column(Integer)
    address_text = Column(String)
    address_length_words = Column(Integer)
    city_tier = Column(Integer)
    
    # Model ki prediction yahan save hogi
    predicted_risk_score = Column(Float, nullable=True)
    is_high_risk = Column(Boolean, default=False)
    
    # Gemini API ka audit result yahan save hoga
    is_address_complete = Column(Boolean, nullable=True)

print("Database tables schema created successfully!")