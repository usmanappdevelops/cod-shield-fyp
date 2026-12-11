import pandas as pd
import numpy as np
import random
import os

# 1 Lakh records set kar rahay hain
NUM_RECORDS = 100000
np.random.seed(42)

print("Generating 100,000 COD order records... Please wait.")

# Basic features generate karna
data = {
    'order_id': range(1, NUM_RECORDS + 1),
    'total_previous_orders': np.random.randint(0, 50, NUM_RECORDS),
    'order_amount_pkr': np.random.randint(500, 25000, NUM_RECORDS),
    'address_length_words': np.random.randint(2, 25, NUM_RECORDS),
    'city_tier': np.random.choice([1, 2, 3], NUM_RECORDS, p=[0.4, 0.4, 0.2])
}

df = pd.DataFrame(data)

# Logic: Jin ke previous orders hain, unki return history calculate karna
df['previous_returns'] = df['total_previous_orders'].apply(lambda x: random.randint(0, x) if x > 0 else 0)

# ML model ke seekhne ke liye hidden patterns banana
def calculate_return_risk(row):
    risk_score = 0
    
    # Return rate 50% se zyada ho toh risk high hai
    if row['total_previous_orders'] > 0:
        return_rate = row['previous_returns'] / row['total_previous_orders']
        if return_rate > 0.5:
            risk_score += 40
            
    # Incomplete address
    if row['address_length_words'] < 5:
        risk_score += 30
        
    # High price item
    if row['order_amount_pkr'] > 15000:
        risk_score += 15
        
    # Remote areas
    if row['city_tier'] == 3:
        risk_score += 15
        
    # Noise for realistic data spread
    risk_score += random.randint(-10, 10)
    
    # Agar score 60 se cross kare toh return (1), warna delivered (0)
    return 1 if risk_score > 60 else 0

# Target variable apply karna
df['is_returned'] = df.apply(calculate_return_risk, axis=1)

# Columns ko sequence mein arrange karna
df = df[['order_id', 'total_previous_orders', 'previous_returns', 'order_amount_pkr', 'address_length_words', 'city_tier', 'is_returned']]

# Current directory mein CSV save karna
file_path = 'cod_dataset_100k.csv'
df.to_csv(file_path, index=False)

print(f"Dataset successfully created! File saved at: {os.path.abspath(file_path)}")