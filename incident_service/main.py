from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from models import IncidentDB
from database import engine,Base
from routes import router as incindent_router

import os

try:
    Base.metadata.create_all(bind=engine)
    print("Incident table created successfully!")
except Exception as e:
    print(f"Error creating tables:{e}")

app=FastAPI(title="Ghabetna Incident Service",version="1.0.0")

UPLOAD_DIR="uploads"
os.makedirs(UPLOAD_DIR,exist_ok=True)

app.mount("/uploads",StaticFiles(directory=UPLOAD_DIR),name="uploads")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], #kif el auth service tetbadel in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"]
)

app.include_router(incindent_router,prefix="/incidents",tags=["Incidents"])

@app.get("/")
def root():
    return{"service":"Ghabetna Incident Service","status":"running"}

@app.get("/health")
def health_check():
    return{"status":"healthy"}