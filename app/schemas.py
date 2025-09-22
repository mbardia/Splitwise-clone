from pydantic import BaseModel, EmailStr
from typing import List, Optional
from datetime import datetime

# --- User Schemas ---
class UserCreate(BaseModel):
    email: EmailStr
    password: str

class UserLogin(BaseModel):
    email: EmailStr
    password: str

class UserResponse(BaseModel):
    id: int
    email: EmailStr

    class Config:
        from_attributes = True


# --- Group Schemas ---
class GroupCreate(BaseModel):
    name: str
    member_ids: List[int]

class GroupResponse(BaseModel):
    id: int
    name: str
    member_ids: List[int]

    class Config:
        from_attributes = True


# --- Expense Schemas ---
class ExpenseCreate(BaseModel):
    paid_by: int
    amount: float
    description: Optional[str] = None
    category: Optional[str] = "general"
    split_between: Optional[List[int]] = None
    settle_up: Optional[bool] = False

class ExpenseResponse(BaseModel):
    id: int
    paid_by: int
    amount: float
    description: Optional[str]
    category: str
    split_between: Optional[List[int]]
    settle_up: bool
    timestamp: datetime

    class Config:
        from_attributes = True
