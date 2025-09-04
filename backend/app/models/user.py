"""用户模型"""

from datetime import datetime
from typing import Optional, List
from sqlalchemy import String, Boolean, DateTime, Integer, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from .base import Base

class User(Base):
    """用户模型"""
    
    __tablename__ = "users"
    
    # 基础字段
    id: Mapped[int] = mapped_column(primary_key=True, index=True)
    username: Mapped[str] = mapped_column(String(50), unique=True, index=True)
    email: Mapped[str] = mapped_column(String(100), unique=True, index=True)
    password_hash: Mapped[str] = mapped_column(String(255))
    
    # 用户信息
    nickname: Mapped[Optional[str]] = mapped_column(String(50))
    avatar_url: Mapped[Optional[str]] = mapped_column(String(255))
    phone: Mapped[Optional[str]] = mapped_column(String(20))
    
    # 状态字段
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)
    is_premium: Mapped[bool] = mapped_column(Boolean, default=False)
    premium_expire_at: Mapped[Optional[datetime]] = mapped_column(DateTime)
    
    # 统计字段
    last_login_at: Mapped[Optional[datetime]] = mapped_column(DateTime)
    login_count: Mapped[int] = mapped_column(Integer, default=0)
    
    # 时间字段
    created_at: Mapped[datetime] = mapped_column(DateTime, default=func.now())
    updated_at: Mapped[datetime] = mapped_column(
        DateTime, 
        default=func.now(), 
        onupdate=func.now()
    )
    
    # 关系映射
    ppt_projects: Mapped[List["PPTProject"]] = relationship(
        "PPTProject", 
        back_populates="owner",
        cascade="all, delete-orphan"
    )
    
    async_tasks: Mapped[List["AsyncTask"]] = relationship(
        "AsyncTask",
        back_populates="user", 
        cascade="all, delete-orphan"
    )
    
    def __repr__(self) -> str:
        return f"<User(id={self.id}, username={self.username})>"