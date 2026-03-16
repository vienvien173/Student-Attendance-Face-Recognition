from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from backend.routers import (
    auth,
    users,
    classes,
    session,
    attendance,
    face
)

app = FastAPI(
    title="Face Attendance API",
    description="API hệ thống điểm danh bằng khuôn mặt",
    version="1.0.0"
)


app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],    
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)



app.include_router(auth.router)                          
app.include_router(users.router, prefix="/users", tags=["Users"])                
app.include_router(classes.router, prefix="/class", tags=["Classes"])          
app.include_router(session.router, prefix="/session", tags=["Sessions"])       
app.include_router(attendance.router, prefix="/attendance", tags=["Attendance"]) 
app.include_router(face.router, prefix="/face", tags=["Face"])                  


@app.get("/")
def root():
    return {"message": "Face Attendance API is running"}
