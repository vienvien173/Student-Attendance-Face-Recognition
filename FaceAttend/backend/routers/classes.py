from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from db import get_db, Class, StudentClass, User
import uuid

router = APIRouter( tags=["Classes"])


# =============================
# TẠO LỚP
# =============================
@router.post("/")
def create_class(data: dict, db: Session = Depends(get_db)):
    class_name = data.get("class_name")
    owner_id = data.get("owner_id")   # MSSV hoặc ID của giảng viên

    if not class_name or not owner_id:
        raise HTTPException(400, "Thiếu class_name hoặc owner_id")

    owner = db.query(User).filter(User.user_id == owner_id).first()
    if not owner:
        raise HTTPException(404, "Không tìm thấy người tạo lớp")

    class_code = str(uuid.uuid4())[:6].upper()

    new_class = Class(
        class_name=class_name,
        class_code=class_code,
        owner_id=owner_id,
    )
    db.add(new_class)
    db.commit()
    db.refresh(new_class)

    link = StudentClass(
        user_id=owner_id,
        class_id=new_class.id,
        role="teacher"
    )
    db.add(link)
    db.commit()

    return {
        "class_id": new_class.id,
        "class_name": new_class.class_name,
        "class_code": new_class.class_code,
        "owner_id": owner_id
    }


# =============================
# SINH VIÊN THAM GIA LỚP BẰNG MÃ
# =============================
@router.post("/join")
def join_class(data: dict, db: Session = Depends(get_db)):
    class_code = data.get("code")
    student_id = data.get("user_id")       # MSSV
    email = data.get("email")              # email xác định tài khoản

    if not class_code or not student_id or not email:
        raise HTTPException(400, "Thiếu dữ liệu đầu vào")

    cls = db.query(Class).filter(Class.class_code == class_code).first()
    if not cls:
        raise HTTPException(404, "Không tìm thấy lớp")

    user = db.query(User).filter(User.email == email).first()
    if not user:
        raise HTTPException(404, "Không tìm thấy tài khoản")

    # Nếu user chưa có MSSV thì cập nhật
    if user.user_id is None:
        user.user_id = student_id
        db.commit()
        db.refresh(user)

    # Kiểm tra MSSV có bị trùng tài khoản khác không
    conflict = db.query(User).filter(
        User.user_id == student_id,
        User.email != user.email
    ).first()

    if conflict:
        raise HTTPException(400, "MSSV này đã thuộc về tài khoản khác")

    # Kiểm tra đã tham gia lớp chưa
    existed = db.query(StudentClass).filter(
        StudentClass.class_id == cls.id,
        StudentClass.user_id == student_id
    ).first()

    if existed:
        return {"message": "Đã tham gia lớp", "class_id": cls.id}

    link = StudentClass(
        user_id=student_id,
        class_id=cls.id,
        role="student"
    )
    db.add(link)
    db.commit()

    return {"message": "Tham gia lớp thành công", "class_id": cls.id}


# =============================
# LẤY DANH SÁCH LỚP CỦA 1 USER
# =============================
@router.get("/user/{user_id}")
def get_my_classes(user_id: str, db: Session = Depends(get_db)):
    links = db.query(StudentClass).filter(
        StudentClass.user_id == user_id
    ).all()

    class_ids = [x.class_id for x in links]

    classes = db.query(Class).filter(Class.id.in_(class_ids)).all()

    result = []
    for cls in classes:
        member_count = db.query(StudentClass).filter(
            StudentClass.class_id == cls.id
        ).count()

        result.append({
            "id": cls.id,
            "class_name": cls.class_name,
            "class_code": cls.class_code,
            "owner_id": cls.owner_id,
            "member_count": member_count
        })

    return result


# =============================
# LẤY CHI TIẾT 1 LỚP
# =============================
@router.get("/{class_id}")
def get_class_detail(class_id: int, db: Session = Depends(get_db)):
    cls = db.query(Class).filter(Class.id == class_id).first()
    if not cls:
        raise HTTPException(404, "Không tìm thấy lớp")

    members = (
        db.query(User, StudentClass.role)
        .join(StudentClass, User.user_id == StudentClass.user_id)
        .filter(StudentClass.class_id == class_id)
        .all()
    )

    formatted_members = []
    for user, role in members:
        formatted_members.append({
            "user_id": user.user_id,
            "name": user.name,
            "role": role
        })

    return {
        "id": cls.id,
        "class_name": cls.class_name,
        "class_code": cls.class_code,
        "owner_id": cls.owner_id,
        "members": formatted_members
    }
