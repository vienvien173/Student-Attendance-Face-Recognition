import datetime
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func

from db import get_db, Attendance, User, Class, ClassSession

router = APIRouter(tags=["Attendance"])


def calculate_status(check_time, start_time):
    diff = (check_time - start_time).total_seconds() / 60

    if diff < 0:
        return "ON_TIME"

    if diff <= 5:
        return "ON_TIME"
    elif diff <= 15:
        return "LATE"
    else:
        return "ABSENT"



@router.post("/checkin/{class_id}/{session_id}/{user_id}")
def checkin(class_id: int, session_id: int, user_id: str, db: Session = Depends(get_db)):

    # ---- Kiểm tra lớp ----
    class_obj = db.query(Class).filter(Class.id == class_id).first()
    if not class_obj:
        raise HTTPException(404, "Class not found")

    # ---- Kiểm tra buổi học ----
    session_obj = db.query(ClassSession).filter(ClassSession.id == session_id).first()
    if not session_obj:
        raise HTTPException(404, "Session not found")

    # ---- Kiểm tra sinh viên ----
    student = db.query(User).filter(User.user_id == user_id).first()
    if not student:
        raise HTTPException(404, "User not found")


    existing = db.query(Attendance).filter(
        Attendance.class_id == class_id,
        Attendance.session_id == session_id,
        Attendance.user_id == user_id
    ).first()

    if existing:
        return {
            "message": "User already checked in",
            "user": student.name,
            "class": class_obj.class_name,
            "session_date": session_obj.session_date,
            "time": existing.timestamp.strftime("%H:%M"),
            "status": existing.status,
            "already": True,
        }

    # ---- Tính trạng thái ----
    now = datetime.datetime.now()
    status = calculate_status(now, session_obj.start_time)

    # ---- Lưu điểm danh ----
    record = Attendance(
        class_id=class_id,
        session_id=session_id,
        user_id=user_id,
        timestamp=now,
        method="auto",
        confidence=None,
        status=status,
    )
    db.add(record)
    db.commit()
    db.refresh(record)

    return {
        "message": "Check-in success",
        "user": student.name,
        "class": class_obj.class_name,
        "session_date": session_obj.session_date,
        "time": now.strftime("%H:%M"),
        "status": status,
        "already": False,
    }



@router.get("/session/{session_id}")
def get_session_attendance(session_id: int, db: Session = Depends(get_db)):


    sub = (
        db.query(
            Attendance.user_id,
            func.min(Attendance.timestamp).label("first_time")
        )
        .filter(Attendance.session_id == session_id)
        .group_by(Attendance.user_id)
        .subquery()
    )

    attendance = (
        db.query(Attendance)
        .join(
            sub,
            (Attendance.user_id == sub.c.user_id) &
            (Attendance.timestamp == sub.c.first_time)
        )
        .all()
    )

    result = []
    for a in attendance:
        user = db.query(User).filter(User.user_id == a.user_id).first()
        result.append({
            "user_id": a.user_id,
            "name": user.name if user else "",
            "time": a.timestamp.strftime("%H:%M"),
            "status": a.status,
        })

    return {
        "session_id": session_id,
        "attendance": result
    }
