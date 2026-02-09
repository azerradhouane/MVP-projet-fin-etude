from fastapi import APIRouter, Depends, HTTPException, status, Query
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy.orm import Session
from datetime import timedelta
from models import Token,User,UserDB,UserCreate
from security import authenticate_user,create_access_token,get_user,get_user_by_email,get_current_active_user,get_password_hash,validate_token,ACCESS_TOKEN_EXPIRE_MINUTES
from database import get_db

router=APIRouter()

@router.post("/token",response_model=Token)
async def login(form_data:OAuth2PasswordRequestForm=Depends(),db: Session=Depends(get_db)):
    user=authenticate_user(db,form_data.username,form_data.password)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect username or password",
            headers={"WWW-Authenticate":"Bearer"}
            )
    access_token=create_access_token(
        data={"sub":user.username},
        expires_delta=timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
        )
    return {"access_token": access_token,"token_type":"bearer"}

@router.post("/register",status_code=201)
def register(user:UserCreate,db: Session=Depends(get_db)):
    if get_user(db,user.username):
        raise HTTPException(status_code=400,detail="User aleady exists")
    if get_user_by_email(db,user.email):
        raise HTTPException(status_code=400,detail="Email already exists")
    db_user=UserDB(
        username=user.username,
        email=user.email,
        full_name=user.full_name,
        role=user.role,
        hashed_password=get_password_hash(user.password),
        disabled=False
    )
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    return {"message":"User created successfully","username":user.username}

@router.get("/profile",response_model=User)
def profile(current_user:User=Depends(get_current_active_user)):
    return current_user

@router.post("/logout")
def logout(current_user:UserDB=Depends(get_current_active_user)):
    return {"message":"Logged out successfully"}

@router.post("/validate")
def calidate_user_token(token:str=Query(...), db: Session=Depends(get_db)):
    user=validate_token(token,db)
    if not user:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED,detail="Invalid or expired token")
    return {
        "username":user.username,
        "email":user.email,
        "role":user.role,
        "disabled":user.disabled
    }