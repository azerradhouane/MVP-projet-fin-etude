from fastapi import FastAPI,Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse
import httpx

app=FastAPI(title="Ghabetna API Gateway", version="1.0.0")

AUTH_SERVICE_URL="http://localhost:8001"
INCIDENT_SERVICE_URL="http://localhost:8002"

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"]
)

async def proxy_request(request:Request, target_url:str):
    """el methode hethy bch tal3eb dawr el proxy mebin el requests w el destinations mte3hom"""
    url=f"{target_url}{request.url.path}"
    if request.url.query:
        url+=f"?{request.url.query}"
    
    body=await request.body()

    async with httpx.AsyncClient() as client:
        try:
            response=await client.request(
                method=request.method,
                url=url,
                headers=dict(request.headers),
                content=body,
                timeout=30.0
            )
            return StreamingResponse(
                iter([response.content]),
                status_code=response.status_code,
                headers=dict(response.headers),
                media_type=response.headers.get("content-type")
            )
        except Exception as e:
            return {"error":f"Service unavailable: {str(e)}"},503
        
@app.api_route("/auth/{path:path}",methods=["GET","POST","PUT","DELETE"])
async def auth_proxy(request:Request,path:str):
    """etheya for all the /auth/* requests li jeyin mn 3and ay service"""
    return await proxy_request(request,AUTH_SERVICE_URL)

@app.api_route("/incidents/{path:path}",methods=["GET","POST","PUT","DELETE"])
async def incidents_proxy(request:Request,path:str):
    """ethey for all the /incidents/* requests li jeyin mn 3and ay service"""
    return await proxy_request(request,INCIDENT_SERVICE_URL)

@app.get("/")
def root():
    return{
        "service":"Ghabetna API Gateway",
        "status":"running",
        "routes":{
            "/auth/*":f"{AUTH_SERVICE_URL}/auth/*",
            "/incidents/*":f"{INCIDENT_SERVICE_URL}/incidents/*"
        }
    }

@app.get("/health")
async def health_check():
    services_status={}
    async with httpx.AsyncClient() as client:
        try:
            response=await client.get(f"{AUTH_SERVICE_URL}/health",timeout=3.0)
            services_status["auth_service"]="healthy" if response.status_code==200 else "unhealthy"
        except:
            services_status["auth_service"]="unavailable"

        try:
            response=await client.get(f"{INCIDENT_SERVICE_URL}/health",timeout=3.0)
            services_status["incident_service"]="healthy" if response.status_code==200 else "unhealthy"
        except:
            services_status["incident_service"]="unavailable"
    
    all_healthy=all(status=="healthy" for status in services_status.values())

    return{
        "status":"healthy" if all_healthy else "degraded",
        "services":services_status
        }