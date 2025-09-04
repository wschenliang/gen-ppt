"""路由模块"""

from fastapi import APIRouter

api_router = APIRouter()

@api_router.get("/health")
async def health_check():
    """健康检查接口"""
    return {"status": "ok", "message": "智能PPT生成系统运行正常"}