from sqlalchemy import Column,Integer,String,Boolean,DateTime
from database import Base
from datetime import datetime
from pydantic import BaseModel
from typing import Optional



class UserDB(Base):
    __tablename__="users"
    id=Column(Integer,primary_key=True,index=True)
    username=Column(String,unique=True,index=True,nullable=False)
    email=Column(String,unique=True,index=True,nullable=False)
    full_name=Column(String)
    role=Column(String,default="agent")
    hashed_password=Column(String,nullable=False)
    disabled=Column(Boolean,default=False)
    created_at=Column(DateTime,default=datetime.utcnow)
    

class Token(BaseModel):
    access_token:str
    token_type:str

class TokenData(BaseModel):
    username: Optional[str]= None

class User(BaseModel):
    username:str
    full_name:Optional[str]= None
    email:Optional[str]= None
    role:str ="agent"
    disabled:bool =False
    class Config:
        from_attributes=True

class UserCreate(BaseModel):
    username:str
    email:str
    full_name:Optional[str]=None
    password:str
    role:str="agent"

class UserInDB(User):
    hashed_password:str