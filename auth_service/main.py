from fastapi import FastAPI
from routes import router as auth_router
from fastapi.middleware.cors import CORSMiddleware
from database import engine,Base

try:
    Base.metadata.create_all(bind=engine)
    print("Tables created successfully")
except Exception as e:
    print(f"Error creating tables: {e}")
    print("Continuing without table creation...")

#instance mt3 FastAPI
app=FastAPI(title="Ghabetna Auth Service",version="1.0.0")
app.include_router(auth_router,prefix="/auth",tags=["Authentication"])


#el configuration mt3 el CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], #etheya lezemha tetbadel in prodeuction t7ot ken el domain mt3 el flutter app
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"]
)

@app.get("/")
def root():
    return {"service":"Ghabetna Auth Service","status":"running"}

@app.get("/health")
def health_check():
    return {"status":"healthy"}
