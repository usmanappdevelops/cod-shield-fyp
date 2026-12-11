import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score
import joblib


# 1. Dataset Load Karna
print("Loading dataset...")
df = pd.read_csv('cod_dataset_100k.csv')

# 2. Features aur Target Set Karna
X = df.drop(columns=['order_id', 'is_returned']) 
y = df['is_returned']

# Data ko 80% Training aur 20% Testing mein divide karna
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

# 3. Models Train Karna
print("Training Random Forest...")
rf_model = RandomForestClassifier(n_estimators=50, random_state=42)
rf_model.fit(X_train, y_train)

print("Training Logistic Regression...")
lr_model = LogisticRegression(max_iter=1000)
lr_model.fit(X_train, y_train)

# 4. Accuracy Check Karna
print("\n--- STEP 1 TESTING RESULTS ---")
rf_acc = accuracy_score(y_test, rf_model.predict(X_test))
lr_acc = accuracy_score(y_test, lr_model.predict(X_test))

print(f"Random Forest Accuracy: {rf_acc * 100:.2f}%")
print(f"Logistic Regression Accuracy: {lr_acc * 100:.2f}%")

# 5. Best Model ko Save Karna
if rf_acc >= lr_acc:
    best_model = rf_model
    print("\nSaving Random Forest as the best model...")
else:
    best_model = lr_model
    print("\nSaving Logistic Regression as the best model...")

joblib.dump(best_model, 'cod_model.pkl')
print("Success: 'cod_model.pkl' is ready for FastAPI integration!")