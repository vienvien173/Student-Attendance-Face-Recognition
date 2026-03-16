from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy.orm import Session
from db import get_db, User
import jwt
import datetime
from typing import Optional
from google.oauth2 import id_token
from google.auth.transport import requests as grequests

router = APIRouter(prefix="/auth", tags=["Auth"])

SECRET_KEY = "supersecretkey123"
ALGORITHM = "HS256"

GOOGLE_CLIENT_ID = "498660987682-dfjn5jf5mt97peug8p411f4pmlqdn5o1.apps.googleusercontent.com"


class GoogleSignInRequest(BaseModel):
    id_token: str


class AuthResponse(BaseModel):
    user_id: str
    name: str
    email: str
    role: str
    token: str


def create_token(user: User):
    payload = {
        "user_id": user.user_id,
        "role": user.role,
        "exp": datetime.datetime.now() + datetime.timedelta(hours=24),
    }
    return jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM)


@router.post("/google", response_model=AuthResponse)
def google_sign_in(data: GoogleSignInRequest, db: Session = Depends(get_db)):
    """Xác thực Google + tạo user_id từ email trường"""

    try:
        idinfo = id_token.verify_oauth2_token(
            data.id_token,
            grequests.Request(),
            GOOGLE_CLIENT_ID,
        )
    except Exception:
        raise HTTPException(status_code=400, detail="Token Google không hợp lệ")

    email = idinfo.get("email")
    name = idinfo.get("name") or email.split("@")[0]

    if not email:
        raise HTTPException(400, "Tài khoản Google không có email")

    # --- Tách user_id từ email ---
    user_code = email.split("@")[0].strip()

    # --- Phân loại role ---
    if user_code.isdigit():
        role = "student"
    else:
        role = "teacher"

    # --- Tìm user theo user_id ---
    user = db.query(User).filter(User.user_id == user_code).first()

    # --- Nếu chưa có user → tạo mới ---
    if not user:
        user = User(
            user_id=user_code,
            name=name,
            email=email,
            role=role,
        )
        db.add(user)
        db.commit()
        db.refresh(user)

    token = create_token(user)

    return AuthResponse(
        user_id=user.user_id,
        name=user.name,
        email=user.email,
        role=user.role,
        token=token,
    )


@router.get("/me")
def get_me(token: str, db: Session = Depends(get_db)):
    """Giải mã token và trả về thông tin user"""

    try:
        data = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        user_id = data.get("user_id")

        user = db.query(User).filter(User.user_id == user_id).first()

        if not user:
            raise HTTPException(404, "Không tìm thấy người dùng")

        return {
            "user_id": user.user_id,
            "name": user.name,
            "email": user.email,
            "role": user.role,
        }

    except jwt.ExpiredSignatureError:
        raise HTTPException(401, "Token đã hết hạn")

    except Exception:
        raise HTTPException(401, "Token không hợp lệ")
