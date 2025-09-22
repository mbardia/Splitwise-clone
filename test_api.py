import requests

BASE_URL = "http://127.0.0.1:8000"

users = [
    {"email": "alice@example.com", "password": "password123"},
    {"email": "bob@example.com", "password": "password123"},
    {"email": "charlie@example.com", "password": "password123"},
]

tokens, user_ids = [], []

print("\n=== Register Users ===")
for u in users:
    r = requests.post(f"{BASE_URL}/auth/register", json=u)
    if r.status_code == 200:
        data = r.json()
        print("✅ Registered:", data)
        user_ids.append(data["id"])
    else:
        print(f"⚠️ Already registered: {u['email']}")
        # login to fetch ID
        r2 = requests.post(f"{BASE_URL}/auth/login", json=u)
        token = r2.json()["access_token"]
        tokens.append(token)
        # call /me to get id
        r3 = requests.get(f"{BASE_URL}/me", headers={"Authorization": f"Bearer {token}"})
        user_ids.append(r3.json()["id"])
print("User IDs:", user_ids)

print("\n=== Group Created ===")
group = {"name": "Roommates", "member_ids": user_ids}
r = requests.post(f"{BASE_URL}/groups", json=group)
print(r.json())
group_id = r.json()["id"]

print("\n=== Add Expenses ===")
expenses = [
    {"paid_by": user_ids[0], "amount": 30, "description": "Groceries", "category": "groceries"},
    {"paid_by": user_ids[1], "amount": 60, "description": "Utilities", "category": "utilities"},
    {"paid_by": user_ids[0], "amount": 50, "description": "Takeout (Alice & Bob)", "category": "takeout", "split_between": [user_ids[0], user_ids[1]]},
    {"paid_by": user_ids[2], "amount": 20, "description": "Charlie settles with Bob", "category": "general", "split_between": [user_ids[1]], "settle_up": True},
]

for e in expenses:
    r = requests.post(f"{BASE_URL}/groups/{group_id}/expenses", json=e)
    print(r.json())

print("\n=== Expenses in Group ===")
r = requests.get(f"{BASE_URL}/groups/{group_id}/expenses")
print(r.json())

print("\n=== Balances ===")
r = requests.get(f"{BASE_URL}/groups/{group_id}/balances")
print(r.json())

print("\n=== Per-user Balances (clean Splitwise-style) ===")
for uid in user_ids:
    r = requests.get(f"{BASE_URL}/groups/{group_id}/users/{uid}")
    print(f"User {uid}:", r.json())

print("\n=== Monthly Summary (2025-09) ===")
month = "2025-09"
r = requests.get(f"{BASE_URL}/groups/{group_id}/summary", params={"month": month})
print(r.json())


