import base64
import io
import datetime
from typing import Optional
from collections import defaultdict

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy.orm import Session

import numpy as np
from PIL import Image, ImageOps
import face_recognition

from db import get_db, User, Embedding
from utils import emb_to_bytes, bytes_to_emb, normalize_embedding, cosine_similarity

router = APIRouter(tags=["Face Registration & Recognition"])


# ======================================================
# Base64 -> numpy image
# ======================================================
def b64_to_image(b64str: str) -> np.ndarray:
    try:
        if "," in b64str:
            b64str = b64str.split(",")[1]

        raw = base64.b64decode(b64str)
        img = Image.open(io.BytesIO(raw))
        img = ImageOps.exif_transpose(img)
        img = img.convert("RGB")

        return np.array(img)

    except Exception as e:
        print("b64_to_image error:", e)
        raise HTTPException(400, "Ảnh base64 không hợp lệ.")


# ======================================================
# 1) ĐĂNG KÝ KHUÔN MẶT
# ======================================================
class FaceRegisterRequest(BaseModel):
    user_id: str
    image_base64: str


class FaceRegisterResponse(BaseModel):
    message: str
    user_id: str
    embedding_dim: int
    embedding_count: int


@router.post("/register", response_model=FaceRegisterResponse)
def register_face(data: FaceRegisterRequest, db: Session = Depends(get_db)):

    user = db.query(User).filter(User.user_id == data.user_id).first()
    if not user:
        raise HTTPException(404, "User không tồn tại.")

    img = b64_to_image(data.image_base64)

    boxes = face_recognition.face_locations(img)
    if len(boxes) == 0:
        raise HTTPException(400, "Không tìm thấy khuôn mặt.")
    if len(boxes) > 1:
        raise HTTPException(400, "Vui lòng chỉ chụp 1 khuôn mặt.")

    encodings = face_recognition.face_encodings(img, boxes)
    if len(encodings) == 0:
        raise HTTPException(400, "Không thể trích xuất embedding.")

    emb = encodings[0].astype("float32")
    dim = len(emb)

    emb_row = Embedding(
        user_id=user.user_id,
        emb=emb_to_bytes(emb),
        dim=dim,
    )
    db.add(emb_row)
    db.commit()

    total = db.query(Embedding).filter(
        Embedding.user_id == user.user_id
    ).count()

    return FaceRegisterResponse(
        message="Đăng ký khuôn mặt thành công",
        user_id=user.user_id,
        embedding_dim=dim,
        embedding_count=total,
    )


# ======================================================
# 2) NHẬN DIỆN KHUÔN MẶT (KHÔNG GHI ATTENDANCE)
# ======================================================
class FaceRecognizeRequest(BaseModel):
    image_base64: str
    class_id: Optional[int] = None
    session_id: Optional[int] = None


class FaceRecognizeResponse(BaseModel):
    status: str
    user_id: Optional[str] = None
    name: Optional[str] = None
    confidence: Optional[float] = None
    timestamp: str
    class_id: Optional[int] = None
    session_id: Optional[int] = None


def load_known_embeddings(db: Session):
    rows = db.query(Embedding).all()
    if not rows:
        return [], []

    embs = []
    ids = []

    for r in rows:
        e = bytes_to_emb(r.emb, dim=r.dim)
        e = normalize_embedding(e)
        embs.append(e)
        ids.append(r.user_id)

    return embs, ids


@router.post("/recognize", response_model=FaceRecognizeResponse)
def recognize_face_api(
    data: FaceRecognizeRequest,
    db: Session = Depends(get_db)
):
    known_embs, known_ids = load_known_embeddings(db)
    if len(known_embs) == 0:
        raise HTTPException(400, "Chưa có dữ liệu khuôn mặt")

    img = b64_to_image(data.image_base64)
    boxes = face_recognition.face_locations(img)

    if len(boxes) == 0:
        return FaceRecognizeResponse(
            status="failed",
            timestamp=datetime.datetime.now().isoformat(),
            class_id=data.class_id,
            session_id=data.session_id,
        )

    encodings = face_recognition.face_encodings(img, boxes)
    if len(encodings) == 0:
        return FaceRecognizeResponse(
            status="failed",
            timestamp=datetime.datetime.now().isoformat(),
            class_id=data.class_id,
            session_id=data.session_id,
        )

    query_emb = normalize_embedding(encodings[0].astype("float32"))

    user_scores = defaultdict(list)

    for emb, uid in zip(known_embs, known_ids):
        sim = cosine_similarity(query_emb, emb)
        user_scores[uid].append(sim)

    # Lấy điểm CAO NHẤT cho mỗi user
    user_best_scores = {
        uid: max(scores) for uid, scores in user_scores.items()
    }

    best_uid = max(user_best_scores, key=user_best_scores.get)
    best_score = float(user_best_scores[best_uid])

    THRESHOLD = 0.50
    if best_score < THRESHOLD:
        return FaceRecognizeResponse(
            status="failed",
            confidence=best_score,
            timestamp=datetime.datetime.now().isoformat(),
            class_id=data.class_id,
            session_id=data.session_id,
        )

    user = db.query(User).filter(User.user_id == best_uid).first()
    if not user:
        return FaceRecognizeResponse(
            status="failed",
            confidence=best_score,
            timestamp=datetime.datetime.now().isoformat(),
            class_id=data.class_id,
            session_id=data.session_id,
        )

    now = datetime.datetime.now()

    return FaceRecognizeResponse(
        status="success",
        user_id=user.user_id,
        name=user.name,
        confidence=best_score,
        timestamp=now.isoformat(),
        class_id=data.class_id,
        session_id=data.session_id,
    )
