from fastapi import FastAPI, Depends, HTTPException
from sqlalchemy.orm import Session
from app import models, schemas, auth
from app.database import engine, Base, get_db
from typing import List
from jose import jwt, JWTError
from fastapi.security import OAuth2PasswordBearer
from fastapi.middleware.cors import CORSMiddleware


Base.metadata.create_all(bind=engine)

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # allow all domains (less secure)
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="auth/login")

@app.get("/")
def root():
    return {"message": "Splitwise clone backend is running 🚀"}


# --- Auth ---
@app.post("/auth/register", response_model=schemas.UserResponse)
def register(user: schemas.UserCreate, db: Session = Depends(get_db)):
    existing = db.query(models.User).filter(models.User.email == user.email).first()
    if existing:
        raise HTTPException(status_code=400, detail="Email already registered")
    hashed_pw = auth.hash_password(user.password)
    new_user = models.User(email=user.email, hashed_password=hashed_pw)
    db.add(new_user)
    db.commit()
    db.refresh(new_user)
    return new_user

@app.post("/auth/login")
def login(user: schemas.UserLogin, db: Session = Depends(get_db)):
    db_user = db.query(models.User).filter(models.User.email == user.email).first()
    if not db_user or not auth.verify_password(user.password, db_user.hashed_password):
        raise HTTPException(status_code=401, detail="Invalid credentials")
    token = auth.create_access_token({"sub": str(db_user.id)})
    return {"access_token": token, "token_type": "bearer"}

@app.get("/me", response_model=schemas.UserResponse)
def me(token: str = Depends(oauth2_scheme), db: Session = Depends(get_db)):
    try:
        payload = jwt.decode(token, auth.SECRET_KEY, algorithms=[auth.ALGORITHM])
        user_id: int = int(payload.get("sub"))
    except JWTError:
        raise HTTPException(status_code=401, detail="Invalid token")
    user = db.query(models.User).filter(models.User.id == user_id).first()
    return user


# --- Groups ---
@app.post("/groups", response_model=schemas.GroupResponse)
def create_group(group: schemas.GroupCreate, db: Session = Depends(get_db)):
    new_group = models.Group(name=group.name)
    db.add(new_group)
    db.commit()
    db.refresh(new_group)
    for uid in group.member_ids:
        gm = models.GroupMember(user_id=uid, group_id=new_group.id)
        db.add(gm)
    db.commit()
    return schemas.GroupResponse(id=new_group.id, name=new_group.name, member_ids=group.member_ids)

@app.get("/groups", response_model=List[schemas.GroupResponse])
def list_groups(db: Session = Depends(get_db)):
    groups = db.query(models.Group).all()
    result = []
    for g in groups:
        member_ids = [m.user_id for m in g.members]
        result.append(schemas.GroupResponse(id=g.id, name=g.name, member_ids=member_ids))
    return result


# --- Expenses ---
@app.post("/groups/{group_id}/expenses", response_model=schemas.ExpenseResponse)
def add_expense(group_id: int, expense: schemas.ExpenseCreate, db: Session = Depends(get_db)):
    group = db.query(models.Group).filter(models.Group.id == group_id).first()
    if not group:
        raise HTTPException(status_code=404, detail="Group not found")

    members = [m.user_id for m in group.members]
    split_list = expense.split_between or members

    new_expense = models.Expense(
        group_id=group_id,
        paid_by=expense.paid_by,
        amount=expense.amount,
        description=expense.description,
        category=expense.category,
        split_between=split_list,
        settle_up=expense.settle_up
    )
    db.add(new_expense)
    db.commit()
    db.refresh(new_expense)
    return new_expense

@app.get("/groups/{group_id}/expenses", response_model=List[schemas.ExpenseResponse])
def list_expenses(group_id: int, db: Session = Depends(get_db)):
    return db.query(models.Expense).filter(models.Expense.group_id == group_id).all()


# --- Balances ---
@app.get("/groups/{group_id}/balances")
def get_balances(group_id: int, db: Session = Depends(get_db)):
    group = db.query(models.Group).filter(models.Group.id == group_id).first()
    if not group:
        raise HTTPException(status_code=404, detail="Group not found")
    members = [m.user_id for m in group.members]
    balances = {uid: 0.0 for uid in members}
    expenses = db.query(models.Expense).filter(models.Expense.group_id == group_id).all()

    for e in expenses:
        split_list = e.split_between or members
        if not split_list:
            continue
        share = e.amount / len(split_list)

        if e.settle_up:
            for uid in split_list:
                balances[e.paid_by] -= e.amount
                balances[uid] += e.amount
        else:
            for uid in split_list:
                balances[uid] -= share
            balances[e.paid_by] += e.amount

    return balances


# --- Per-user group view ---
@app.get("/groups/{group_id}/users/{user_id}")
def get_user_balance(group_id: int, user_id: int, db: Session = Depends(get_db)):
    balances = get_balances(group_id, db)
    if user_id not in balances:
        raise HTTPException(status_code=400, detail="User not in this group")

    owes, owed_by = [], []

    # Separate creditors (positive balance) and debtors (negative balance)
    creditors = {uid: bal for uid, bal in balances.items() if bal > 0}
    debtors   = {uid: -bal for uid, bal in balances.items() if bal < 0}

    # Focus on this user
    if balances[user_id] > 0:  # user is a creditor
        amount_left = balances[user_id]
        for debtor_id, amount_owed in debtors.items():
            if amount_left <= 0:
                break
            pay_amount = min(amount_left, amount_owed)
            owed_by.append({"from": debtor_id, "amount": pay_amount})
            amount_left -= pay_amount

    elif balances[user_id] < 0:  # user is a debtor
        amount_left = -balances[user_id]
        for creditor_id, amount_owed in creditors.items():
            if amount_left <= 0:
                break
            pay_amount = min(amount_left, amount_owed)
            owes.append({"to": creditor_id, "amount": pay_amount})
            amount_left -= pay_amount

    return {
        "user_id": user_id,
        "group_id": group_id,
        "balance": balances[user_id],
        "owes": owes,
        "owed_by": owed_by,
    }


@app.get("/groups/{group_id}/members")
def list_group_members(group_id: int, db: Session = Depends(get_db)):
    group = db.query(models.Group).filter(models.Group.id == group_id).first()
    if not group:
        raise HTTPException(status_code=404, detail="Group not found")

    members = []
    for gm in group.members:
        user = db.query(models.User).filter(models.User.id == gm.user_id).first()
        if user:
            members.append({"id": user.id, "email": user.email})
    return members


from datetime import datetime

@app.get("/groups/{group_id}/summary")
def get_summary(group_id: int, month: str, db: Session = Depends(get_db)):
    try:
        # Parse YYYY-MM into a datetime
        start = datetime.strptime(month, "%Y-%m")
    except ValueError:
        raise HTTPException(status_code=400, detail="Invalid month format, use YYYY-MM")

    # Calculate first day of next month
    if start.month == 12:
        end = start.replace(year=start.year + 1, month=1)
    else:
        end = start.replace(month=start.month + 1)

    # Filter by range
    expenses = db.query(models.Expense).filter(
        models.Expense.group_id == group_id,
        models.Expense.timestamp >= start,
        models.Expense.timestamp < end
    ).all()

    summary = {}
    for e in expenses:
        summary[e.category] = summary.get(e.category, 0) + e.amount
    return summary

