from datetime import datetime,timedelta,timezone
from jose import jwt, JWTError
import bcrypt
from fastapi import Depends, HTTPException, FastAPI, status
from fastapi.security import OAuth2PasswordBearer
from sqlalchemy.orm import Session
from database import get_db
from models import TokenData, UserInDB,User,UserDB

SECRET_KEY="d63cae10c6c00870efb097b3c098f4c6678f985fd1359ab771832f7dde36d841"
ALGORITHM="HS256"
ACCESS_TOKEN_EXPIRE_MINUTES=30

oauth_2_scheme=OAuth2PasswordBearer(tokenUrl="auth/token")

def verify_password(plain_password:str,hashed_password:str)-> bool:
    return bcrypt.checkpw(plain_password.encode('utf-8'),hashed_password.encode('utf-8'))

def get_password_hash(password:str)->str:
    return bcrypt.hashpw(password.encode('utf-8'),bcrypt.gensalt()).decode('utf-8')

def get_user(db:Session,username:str):
    return db.query(UserDB).filter(UserDB.username==username).first()

def get_user_by_email(db: Session,email:str):
    return db.query(UserDB).filter(UserDB.email==email).first()

def authenticate_user(db:Session,username:str,password:str):
    user=get_user(db,username)
    if not user:
        return None
    if not verify_password(password,user.hashed_password):
        return None
    return user

def create_access_token(data:dict,expires_delta: timedelta | None=None):
    to_encode=data.copy()
    if expires_delta:
        expire=datetime.now(timezone.utc)+expires_delta
    else:
        expire=datetime.now(timezone.utc)+timedelta(minutes=15)
    to_encode.update({"exp":expire})
    return jwt.encode(to_encode,SECRET_KEY,algorithm=ALGORITHM)

async def get_current_user(token:str=Depends(oauth_2_scheme),db: Session=Depends(get_db)):
    credential_exception=HTTPException(status_code=status.HTTP_401_UNAUTHORIZED,detail="Could not validate credentials",headers={"WWW-Authenticate":"Bearer"})
    try:
        payload=jwt.decode(token,SECRET_KEY,algorithms=[ALGORITHM])
        username: str=payload.get("sub")
        if username is None:
            raise credential_exception
        token_data=TokenData(username=username)
    except JWTError:
        raise credential_exception
    user=get_user(db,username=token_data.username)
    if user is None:
        raise credential_exception
    return user

def get_current_active_user(current_user:UserDB=Depends(get_current_user)):
    if(current_user.disabled):
        raise HTTPException(status_code=400,detail="Inactive user")
    return current_user
def validate_token(token:str,db:Session):
    try:
        payload=jwt.decode(token,SECRET_KEY,algorithms=[ALGORITHM])
        username:str=payload.get("sub")
        if username is None:
            return None
        user=get_user(db,username)
        if user and not user.disabled:
            return user
        return None
    except JWTError:
        return None