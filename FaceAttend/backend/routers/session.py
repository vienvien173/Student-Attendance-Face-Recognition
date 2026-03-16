# session.py
from typing import Optional
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from pydantic import BaseModel
import datetime

from db import get_db, ClassSession, Class


router = APIRouter(tags=["Class Session"])


# ============================
# REQUEST MODEL
# ============================

class SessionCreate(BaseModel):
    class_id: int
    room: Optional[str] = None
    session_title: Optional[str] = None

    # Ngày buổi học (nếu không gửi => lấy hôm nay)
    session_date: Optional[datetime.date] = None

    # Thời điểm bắt đầu buổi học (nếu không gửi => dùng giờ hiện tại)
    start_time: Optional[datetime.datetime] = None

    # Thời điểm kết thúc (không bắt buộc)
    end_time: Optional[datetime.datetime] = None


# ============================
# API: TẠO BUỔI HỌC
# ============================

@router.post("/create")
def create_session(data: SessionCreate, db: Session = Depends(get_db)):
    # 1. Kiểm tra lớp tồn tại
    class_item = db.query(Class).filter(Class.id == data.class_id).first()
    if not class_item:
        raise HTTPException(status_code=404, detail="Không tìm thấy lớp")

    now = datetime.datetime.now() 



    if data.session_date is None:
        session_date = now.date()
    else:
        session_date = data.session_date

    # 3. Nếu không gửi start_time => dùng thời điểm hiện tại
    if data.start_time is None:
        start_time = now
    else:
        start_time = data.start_time

    # 4. end_time có thể None
    end_time = data.end_time

    # 5. Gộp ngày + giờ cho start_time / end_time
    start_time_final = datetime.datetime(
        year=session_date.year,
        month=session_date.month,
        day=session_date.day,
        hour=start_time.hour,
        minute=start_time.minute,
        second=start_time.second,
    )

    end_time_final = None
    if end_time is not None:
        end_time_final = datetime.datetime(
            year=session_date.year,
            month=session_date.month,
            day=session_date.day,
            hour=end_time.hour,
            minute=end_time.minute,
            second=end_time.second,
        )

    # 6. Tạo bản ghi buổi học
    session = ClassSession(
        class_id=data.class_id,
        room=data.room,
        session_date=datetime.datetime(
            session_date.year, session_date.month, session_date.day
        ),
        session_title=data.session_title,   
        start_time=start_time_final,
        end_time=end_time_final,
    )

    db.add(session)
    db.commit()
    db.refresh(session)

    # 7. Trả về cho Flutter (có session_title)
    return {
        "message": "Tạo buổi học thành công",
        "session": {
            "id": session.id,
            "class_id": session.class_id,
            "room": session.room,
            "session_date": session.session_date,
            "start_time": session.start_time,
            "end_time": session.end_time,
            "session_title": session.session_title,
        },
    }


# ============================
# API: LẤY DANH SÁCH BUỔI HỌC CỦA MỘT LỚP
# ============================

@router.get("/class/{class_id}")
def get_sessions_by_class(class_id: int, db: Session = Depends(get_db)):
    sessions = (
        db.query(ClassSession)
        .filter(ClassSession.class_id == class_id)
        .order_by(ClassSession.start_time.desc())  
        .all()
    )

    return [
        {
            "id": s.id,
            "class_id": s.class_id,
            "room": s.room,
            "session_date": s.session_date,
            "start_time": s.start_time,
            "end_time": s.end_time,
            "session_title": s.session_title,  
        }
        for s in sessions
    ]


# ============================
# API: LẤY CHI TIẾT 1 BUỔI HỌC
# ============================

@router.get("/{session_id}")
def get_session_detail(session_id: int, db: Session = Depends(get_db)):
    s = (
        db.query(ClassSession)
        .filter(ClassSession.id == session_id)
        .first()
    )
    if not s:
        raise HTTPException(status_code=404, detail="Không tìm thấy buổi học")

    return {
        "id": s.id,
        "class_id": s.class_id,
        "room": s.room,
        "session_date": s.session_date,
        "start_time": s.start_time,
        "end_time": s.end_time,
        "session_title": s.session_title,  
    }
