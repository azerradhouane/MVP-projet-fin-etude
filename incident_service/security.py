import httpx
from fastapi import Depends,HTTPException,status
from fastapi.security import OAuth2PasswordBearer

AUTH_SERVICE_URL = "http://localhost:8001"

oauth2_scheme = OAuth2PasswordBearer(tokenUrl=f"{AUTH_SERVICE_URL}/auth/token")

async def get_current_user(token:str=Depends(oauth2_scheme)):
    async with httpx.AsyncClient() as client:
        try:
            response=await client.post(
                f"{AUTH_SERVICE_URL}/auth/validate",
                params={"token":token},
                timeout=5.0
                )
            if response.status_code==200:
                user_data=response.json()
                print(f"Token validation for user:{user_data['username']}")
                return user_data
            else:
                print(f"Token validation failed: {response.status_code}")
                raise HTTPException(
                    status_code=status.HTTP_401_UNAUTHORIZED,
                    detail="Could not validate credentials"
                )
        except httpx.RequestError as e:
            print(f" Auth service unavailable: {e}")
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="Auth service unavailable"
            )