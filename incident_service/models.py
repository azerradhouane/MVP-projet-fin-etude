from sqlalchemy import Column,Integer,String,DateTime,Text
from database import Base
from datetime import datetime,timezone
from pydantic import BaseModel
from typing import Optional

class IncidentDB(Base):
    __tablename__="incidents"
    id=Column(Integer,primary_key=True,index=True)
    description=Column(Text,nullable=False)
    image_url=Column(String(500),nullable=True)
    status=Column(String,default="pending") #etheya bch tkoun pending,in_progress,resolved
    username=Column(String,index=True,nullable=False)
    created_at=Column(DateTime,default=datetime.now(timezone.utc))
    

class IncidentCreate(BaseModel):
    description: str

class Incident(BaseModel):
    id:int
    description:str
    image_url:Optional[str]=None
    status:str
    created_at:datetime

    class Config:
        from_attributes=True

class IncidentResponse(BaseModel):
    message:str
    incident:Incident
     
     
     
            
