"""路由模块"""

from fastapi import APIRouter

from app.routes.auth import router as auth_router
from app.routes.users import router as users_router
from app.routes.documents import router as documents_router
from app.routes.projects import router as projects_router
from app.routes.templates import router as templates_router
from app.routes.tasks import router as tasks_router

api_router = APIRouter()

# 注册各个模块的路由
api_router.include_router(auth_router, prefix="/auth", tags=["认证"])
api_router.include_router(users_router, prefix="/users", tags=["用户管理"])
api_router.include_router(documents_router, prefix="/documents", tags=["文档管理"])
api_router.include_router(projects_router, prefix="/projects", tags=["项目管理"])
api_router.include_router(templates_router, prefix="/templates", tags=["模板管理"])
api_router.include_router(tasks_router, prefix="/tasks", tags=["任务管理"])