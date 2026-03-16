from sqlalchemy import (
    create_engine, Column, Integer, String, LargeBinary,
    Float, DateTime, ForeignKey
)
from sqlalchemy.orm import declarative_base, sessionmaker, relationship, scoped_session
import datetime


DATABASE_URL = "postgresql+psycopg2://postgres:123123@localhost:5432/face_attend"

engine = create_engine(
    DATABASE_URL,
    echo=False,
    pool_pre_ping=True,
    pool_size=10,
    max_overflow=20
)

Base = declarative_base()
SessionLocal = scoped_session(sessionmaker(bind=engine))

def get_session():
    return SessionLocal()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


# ===========================
# USER
# ===========================
class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, autoincrement=True)  # internal DB id
    user_id = Column(String, unique=True, nullable=False)       # MSSV hoặc mã GV, key map dataset
    name = Column(String, nullable=False)
    email = Column(String, unique=True, nullable=True)          # Google login email
    role = Column(String, default="student")                  # student | teacher
    created_at = Column(DateTime, default=datetime.datetime.utcnow)

    embeddings = relationship("Embedding", back_populates="user", cascade="all, delete-orphan")
    attendance = relationship("Attendance", back_populates="user", cascade="all, delete-orphan")
    classes = relationship("StudentClass", back_populates="user", cascade="all, delete-orphan")

    def __repr__(self):
        return f"<User {self.user_id} - {self.name} ({self.role})>"


# EMBEDDING
class Embedding(Base):
    __tablename__ = "embeddings"

    id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(String, ForeignKey("users.user_id", ondelete="CASCADE"), nullable=False)
    emb = Column(LargeBinary, nullable=False)
    dim = Column(Integer, nullable=False)
    created_at = Column(DateTime, default=datetime.datetime.utcnow)

    user = relationship("User", back_populates="embeddings")



# CLASS

class Class(Base):
    __tablename__ = "classes"

    id = Column(Integer, primary_key=True, autoincrement=True)
    class_name = Column(String, nullable=False)
    class_code = Column(String, unique=True, nullable=False)
    owner_id = Column(String, ForeignKey("users.user_id", ondelete="SET NULL"))  # GV phụ trách

    owner = relationship("User")
    students = relationship("StudentClass", back_populates="class_", cascade="all, delete-orphan")
    sessions = relationship("ClassSession", back_populates="class_", cascade="all, delete-orphan")


# CLASS SESSION
class ClassSession(Base):
    __tablename__ = "class_sessions"

    id = Column(Integer, primary_key=True, autoincrement=True)
    class_id = Column(Integer, ForeignKey("classes.id", ondelete="CASCADE"))

    # Ngày của buổi học (để lọc, hiển thị)
    session_date = Column(DateTime, default=datetime.datetime.utcnow)

    
    # Thời điểm bắt đầu buổi học (dùng để tính ON_TIME / LATE / ABSENT)
    start_time = Column(DateTime, nullable=False)

    # Thời điểm kết thúc (có thể None)
    end_time = Column(DateTime, nullable=True)
    session_title = Column(String, nullable=True) 
    room = Column(String, nullable=True)

    class_ = relationship("Class", back_populates="sessions")


# STUDENT-CLASS
class StudentClass(Base):
    __tablename__ = "student_classes"

    id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(String, ForeignKey("users.user_id", ondelete="CASCADE"), nullable=False)
    class_id = Column(Integer, ForeignKey("classes.id", ondelete="CASCADE"), nullable=False)
    role = Column(String, default="student")
    joined_at = Column(DateTime, default=datetime.datetime.utcnow)

    user = relationship("User", back_populates="classes")
    class_ = relationship("Class", back_populates="students")


# ATTENDANCE
class Attendance(Base):
    __tablename__ = "attendance"

    id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(String, ForeignKey("users.user_id", ondelete="CASCADE"), nullable=False)
    class_id = Column(Integer, ForeignKey("classes.id", ondelete="SET NULL"))
    session_id = Column(Integer, ForeignKey("class_sessions.id", ondelete="SET NULL"))

    timestamp = Column(DateTime, default=datetime.datetime.utcnow)
    method = Column(String, default="auto")
    confidence = Column(Float, default=None)


    status = Column(String, nullable=True)

    user = relationship("User", back_populates="attendance")
    class_ = relationship("Class")
    session = relationship("ClassSession")



# Initialize database
Base.metadata.create_all(engine)
print("Database initialized")
