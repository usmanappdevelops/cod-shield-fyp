from database import engine, Base
# Yahan models import karna zaroori hai taake SQLAlchemy unhein parh sakay
import models

print("PostgreSQL mein tables create ho rahi hain...")

# Yeh line asal mein database mein ja kar tables banati hai
Base.metadata.create_all(bind=engine)

print("Tables successfully ban chuki hain! Ab aap pgAdmin check kar sakte hain.")