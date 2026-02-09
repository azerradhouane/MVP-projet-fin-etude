from fastapi import APIRouter,Depends,HTTPException,UploadFile,File,Form
from sqlalchemy.orm import Session
from typing import List
import os
import shutil
from datetime import datetime
from models import Incident,IncidentCreate,IncidentDB
from database import get_db
from security import get_current_user

router=APIRouter()

UPLOAD_DIR="uploads"
os.makedirs(UPLOAD_DIR,exist_ok=True)

@router.post("/create",response_model=Incident,status_code=201)
async def create_incident(
    description:str=Form(...),
    image:UploadFile=File(None),
    current_user:dict=Depends(get_current_user),
    db:Session=Depends(get_db)
):
    image_url=None
    if image:
        timestamp=datetime.now().strftime("%Y%m%d_%H%M%S")
        filename=f"{current_user['username']}_{timestamp}_{image.filename}"
        file_path=os.path.join(UPLOAD_DIR,filename)

        with open(file_path,"wb") as buffer:
            shutil.copyfileobj(image.file,buffer)

        image_url=file_path
        print(f"Image Saved: {file_path}")
    
    db_incident=IncidentDB(
        username=current_user["username"],
        description=description,
        image_url=image_url,
        status="pending"
    )
    db.add(db_incident)
    db.commit()
    db.refresh(db_incident)
    print(f"Incident created by {current_user['username']}: {description[:50]}...")
    return db_incident

@router.get("/list",response_model=List[Incident])
def list_incidents(
    current_user:dict=Depends(get_current_user),
    db:Session=Depends(get_db)
):
    if current_user["role"]=="moderator":
        incidents=db.query(IncidentDB).order_by(IncidentDB.created_at.desc()).all()
        print(f" Moderator {current_user['username']} viewing all incidents")
    else:
        incidents=db.query(IncidentDB).filter(
            IncidentDB.username==current_user["username"]
        ).order_by(IncidentDB.created_at.desc()).all()
        print(f" Agent {current_user['username']} viewing their incidents")
    return incidents

@router.get("/{incident_id}",response_model=Incident)
def get_incident(
    incident_id:int,
    current_user:dict=Depends(get_current_user),
    db:Session=Depends(get_db)
):
    incident=db.query(IncidentDB).filter(IncidentDB.id==incident_id).first()
    if not incident:
        raise HTTPException(status_code=404,detail="Incident Not Found!")
    
    if current_user["role"]!="moderator" and incident.username !=current_user["username"]:
        raise HTTPException(status_code=403,detail="Not authorized to view this incident")
    
    return incident