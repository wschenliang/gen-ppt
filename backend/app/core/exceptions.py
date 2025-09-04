"""异常处理模块"""

from typing import Any, Dict
from fastapi import FastAPI, Request, status
from fastapi.responses import JSONResponse
from fastapi.exceptions import RequestValidationError, HTTPException
from pydantic import ValidationError
import structlog

logger = structlog.get_logger(__name__)

# 自定义异常类
class PPTGeneratorException(Exception):
    """PPT生成系统基础异常"""
    def __init__(self, message: str, code: str = "UNKNOWN_ERROR", status_code: int = 400):
        self.message = message
        self.code = code
        self.status_code = status_code
        super().__init__(self.message)

class DocumentParseException(PPTGeneratorException):
    """文档解析异常"""
    def __init__(self, message: str = "文档解析失败"):
        super().__init__(message, "DOCUMENT_PARSE_ERROR", 400)

class AIServiceException(PPTGeneratorException):
    """AI服务异常"""
    def __init__(self, message: str = "AI服务不可用"):
        super().__init__(message, "AI_SERVICE_ERROR", 503)

class TemplateNotFoundException(PPTGeneratorException):
    """模板未找到异常"""
    def __init__(self, message: str = "模板不存在"):
        super().__init__(message, "TEMPLATE_NOT_FOUND", 404)

class UserNotFoundException(PPTGeneratorException):
    """用户未找到异常"""
    def __init__(self, message: str = "用户不存在"):
        super().__init__(message, "USER_NOT_FOUND", 404)

class ProjectNotFoundException(PPTGeneratorException):
    """项目未找到异常"""
    def __init__(self, message: str = "项目不存在"):
        super().__init__(message, "PROJECT_NOT_FOUND", 404)

class TaskNotFoundException(PPTGeneratorException):
    """任务未找到异常"""
    def __init__(self, message: str = "任务不存在"):
        super().__init__(message, "TASK_NOT_FOUND", 404)

class AuthenticationException(PPTGeneratorException):
    """认证异常"""
    def __init__(self, message: str = "认证失败"):
        super().__init__(message, "AUTHENTICATION_ERROR", 401)

class AuthorizationException(PPTGeneratorException):
    """授权异常"""
    def __init__(self, message: str = "权限不足"):
        super().__init__(message, "AUTHORIZATION_ERROR", 403)

class RateLimitException(PPTGeneratorException):
    """频率限制异常"""
    def __init__(self, message: str = "请求频率超限"):
        super().__init__(message, "RATE_LIMIT_EXCEEDED", 429)

def setup_exception_handlers(app: FastAPI) -> None:
    """设置异常处理器"""
    
    @app.exception_handler(PPTGeneratorException)
    async def ppt_generator_exception_handler(
        request: Request, 
        exc: PPTGeneratorException
    ) -> JSONResponse:
        """处理自定义异常"""
        logger.error(
            "应用异常",
            error_code=exc.code,
            error_message=exc.message,
            status_code=exc.status_code,
            path=request.url.path,
            method=request.method
        )
        
        return JSONResponse(
            status_code=exc.status_code,
            content={
                "success": False,
                "error": {
                    "code": exc.code,
                    "message": exc.message
                },
                "timestamp": None,  # 会被中间件添加
                "trace_id": None    # 会被中间件添加
            }
        )
    
    @app.exception_handler(HTTPException)
    async def http_exception_handler(
        request: Request, 
        exc: HTTPException
    ) -> JSONResponse:
        """处理HTTP异常"""
        logger.warning(
            "HTTP异常",
            status_code=exc.status_code,
            detail=exc.detail,
            path=request.url.path,
            method=request.method
        )
        
        return JSONResponse(
            status_code=exc.status_code,
            content={
                "success": False,
                "error": {
                    "code": f"HTTP_{exc.status_code}",
                    "message": exc.detail
                },
                "timestamp": None,
                "trace_id": None
            }
        )
    
    @app.exception_handler(RequestValidationError)
    async def validation_exception_handler(
        request: Request,
        exc: RequestValidationError
    ) -> JSONResponse:
        """处理请求验证异常"""
        logger.warning(
            "请求验证异常",
            errors=exc.errors(),
            path=request.url.path,
            method=request.method
        )
        
        return JSONResponse(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            content={
                "success": False,
                "error": {
                    "code": "VALIDATION_ERROR",
                    "message": "请求参数验证失败",
                    "details": exc.errors()
                },
                "timestamp": None,
                "trace_id": None
            }
        )
    
    @app.exception_handler(ValidationError)
    async def pydantic_validation_exception_handler(
        request: Request,
        exc: ValidationError
    ) -> JSONResponse:
        """处理Pydantic验证异常"""
        logger.warning(
            "数据验证异常",
            errors=exc.errors(),
            path=request.url.path,
            method=request.method
        )
        
        return JSONResponse(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            content={
                "success": False,
                "error": {
                    "code": "DATA_VALIDATION_ERROR",
                    "message": "数据验证失败",
                    "details": exc.errors()
                },
                "timestamp": None,
                "trace_id": None
            }
        )
    
    @app.exception_handler(Exception)
    async def general_exception_handler(
        request: Request,
        exc: Exception
    ) -> JSONResponse:
        """处理通用异常"""
        logger.error(
            "未处理的异常",
            error_type=type(exc).__name__,
            error_message=str(exc),
            path=request.url.path,
            method=request.method,
            exc_info=exc
        )
        
        return JSONResponse(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            content={
                "success": False,
                "error": {
                    "code": "INTERNAL_SERVER_ERROR",
                    "message": "服务器内部错误"
                },
                "timestamp": None,
                "trace_id": None
            }
        )