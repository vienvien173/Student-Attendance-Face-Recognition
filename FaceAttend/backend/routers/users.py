from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from pydantic import BaseModel
from typing import Optional, List

from db import get_db, User, Embedding

router = APIRouter( tags=["Users"])


# =============================
# Pydantic Schemas
# =============================

class UserCreate(BaseModel):
    name: str
    email: str


class UserResponse(BaseModel):
    user_id: str
    name: str
    email: str
    role: str

    class Config:
        orm_mode = True


class UserUpdate(BaseModel):
    name: Optional[str] = None
    role: Optional[str] = None


# =============================
# HÀM TÁCH USER_ID VÀ ROLE TỪ EMAIL
# =============================
def extract_user_info(email: str):
    username = email.split("@")[0]

    if username.isdigit():
        return username, "student"
    return username, "teacher"


# =============================
# TẠO USER (tự sinh user_id + role)
# =============================
@router.post("/", response_model=UserResponse)
def create_user(data: UserCreate, db: Session = Depends(get_db)):
    user_id, role = extract_user_info(data.email)

    existing = db.query(User).filter(User.user_id == user_id).first()
    if existing:
        raise HTTPException(400, "User ID đã tồn tại")

    email_exists = db.query(User).filter(User.email == data.email).first()
    if email_exists:
        raise HTTPException(400, "Email đã tồn tại")

    user = User(
        user_id=user_id,
        name=data.name,
        email=data.email,
        role=role
    )

    db.add(user)
    db.commit()
    db.refresh(user)

    return user


# =============================
# LẤY DANH SÁCH USER
# =============================
@router.get("/", response_model=List[UserResponse])
def get_all_users(db: Session = Depends(get_db)):
    users = db.query(User).order_by(User.created_at.desc()).all()
    return users


# =============================
# LẤY CHI TIẾT USER THEO user_id
# =============================
@router.get("/{user_id}", response_model=UserResponse)
def get_user_detail(user_id: str, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.user_id == user_id).first()
    if not user:
        raise HTTPException(404, "Không tìm thấy user")
    return user


# =============================
# UPDATE USER
# =============================
@router.put("/{user_id}", response_model=UserResponse)
def update_user(user_id: str, data: UserUpdate, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.user_id == user_id).first()
    if not user:
        raise HTTPException(404, "Không tìm thấy user")

    if data.name is not None:
        if len(data.name.strip()) == 0:
            raise HTTPException(400, "Tên không được để trống")
        user.name = data.name

    if data.role is not None:
        if data.role not in ["student", "teacher", "admin"]:
            raise HTTPException(400, "Role không hợp lệ")
        user.role = data.role

    db.commit()
    db.refresh(user)
    return user


# =============================
# XOÁ USER + embeddings
# =============================
@router.delete("/{user_id}")
def delete_user(user_id: str, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.user_id == user_id).first()
    if not user:
        raise HTTPException(404, "Không tìm thấy user")

    db.query(Embedding).filter(Embedding.user_id == user_id).delete()

    db.delete(user)
    db.commit()

    return {"message": "Xóa user thành công"}
