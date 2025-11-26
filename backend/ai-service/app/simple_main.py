"""
Senior MHealth AI Service - Minimal Version
Simple FastAPI application for Cloud Run deployment
"""

import os
import logging
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

# 로깅 설정
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# 기본 모델
class HealthResponse(BaseModel):
    status: str
    service: str
    version: str

class AnalysisResponse(BaseModel):
    status: str
    message: str
    user_id: str = None
    analysis: dict = None

# FastAPI 앱 생성
app = FastAPI(
    title="Senior MHealth AI Service",
    description="정신건강 텍스트 분석 서비스",
    version="1.0.0"
)

# CORS 설정
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/", response_model=HealthResponse)
async def root():
    """루트 엔드포인트"""
    return HealthResponse(
        status="healthy",
        service="senior-mhealth-ai",
        version="1.0.0"
    )

@app.get("/health", response_model=HealthResponse)
async def health_check():
    """헬스체크 엔드포인트"""
    return HealthResponse(
        status="healthy",
        service="senior-mhealth-ai",
        version="1.0.0"
    )

@app.post("/analyze")
async def analyze(text: str = None, user_id: str = None):
    """텍스트 분석 엔드포인트 (데모)"""
    logger.info(f"분석 요청: user_id={user_id}, text_length={len(text) if text else 0}")
    
    return AnalysisResponse(
        status="success",
        message="분석 완료",
        user_id=user_id,
        analysis={
            "depression_score": 0.3,
            "anxiety_score": 0.2,
            "cognitive_function": 0.8,
            "overall_status": "정상 범위"
        }
    )

@app.post("/test")
async def test():
    """테스트 엔드포인트"""
    return {
        "status": "ok",
        "message": "AI Service is running"
    }

if __name__ == "__main__":
    import uvicorn
    port = int(os.getenv("PORT", 8080))
    uvicorn.run(app, host="0.0.0.0", port=port)
