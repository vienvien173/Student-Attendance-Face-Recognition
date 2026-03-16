from pydantic import BaseModel
from datetime import datetime
from typing import Optional


class AttendanceCreate(BaseModel):
    user_id: str
    class_id: Optional[int] = None
    session_id: Optional[int] = None     
    method: Optional[str] = "manual"     


class AttendanceResponse(BaseModel):
    id: int
    user_id: str
    class_id: Optional[int] = None
    session_id: Optional[int] = None
    timestamp: datetime
    method: str
    confidence: Optional[float] = None

    status: Optional[str] = None

    class Config:
        orm_mode = True
