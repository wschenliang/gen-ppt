#!/bin/bash

# 智能PPT生成系统 - 开发环境启动脚本

set -e

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查命令是否存在
check_command() {
    if ! command -v $1 &> /dev/null; then
        log_error "$1 命令未找到，请先安装 $1"
        exit 1
    fi
}

# 检查端口是否被占用
check_port() {
    if lsof -Pi :$1 -sTCP:LISTEN -t >/dev/null 2>&1; then
        log_warning "端口 $1 已被占用"
        return 1
    fi
    return 0
}

# 创建环境配置文件
setup_env() {
    log_info "检查环境配置文件..."
    
    if [ ! -f ".env" ]; then
        log_info "创建 .env 文件..."
        cp .env.example .env
        log_warning "请编辑 .env 文件并设置正确的配置值"
    fi
    
    if [ ! -f "frontend/.env" ]; then
        log_info "创建前端 .env 文件..."
        cp frontend/.env.example frontend/.env
    fi
}

# 启动数据库服务
start_database() {
    log_info "启动数据库服务..."
    
    # 检查Docker是否运行
    if ! docker info >/dev/null 2>&1; then
        log_error "Docker 未运行，请先启动 Docker"
        exit 1
    fi
    
    # 启动数据库容器
    log_info "启动 MySQL 和 Redis 容器..."
    docker-compose -f docker/docker-compose.dev.yml up -d mysql redis minio
    
    # 等待数据库启动
    log_info "等待数据库启动..."
    sleep 10
    
    # 检查数据库连接
    for i in {1..30}; do
        if docker-compose -f docker/docker-compose.dev.yml exec mysql mysqladmin ping -h"localhost" --silent; then
            log_success "MySQL 数据库已启动"
            break
        fi
        
        if [ $i -eq 30 ]; then
            log_error "MySQL 数据库启动超时"
            exit 1
        fi
        
        log_info "等待 MySQL 启动... ($i/30)"
        sleep 2
    done
    
    # 检查Redis连接
    if docker-compose -f docker/docker-compose.dev.yml exec redis redis-cli ping; then
        log_success "Redis 缓存已启动"
    else
        log_error "Redis 启动失败"
        exit 1
    fi
}

# 初始化后端环境
init_backend() {
    log_info "初始化后端环境..."
    
    cd backend
    
    # 检查Python版本
    if ! python3 --version | grep -q "3.11\|3.12"; then
        log_warning "建议使用 Python 3.11 或更高版本"
    fi
    
    # 创建虚拟环境
    if [ ! -d "venv" ]; then
        log_info "创建 Python 虚拟环境..."
        python3 -m venv venv
    fi
    
    # 激活虚拟环境
    log_info "激活虚拟环境..."
    source venv/bin/activate
    
    # 升级pip
    pip install --upgrade pip
    
    # 安装依赖
    log_info "安装 Python 依赖..."
    pip install -r requirements-dev.txt
    
    # 运行数据库迁移
    log_info "运行数据库迁移..."
    alembic upgrade head
    
    cd ..
}

# 初始化前端环境
init_frontend() {
    log_info "初始化前端环境..."
    
    cd frontend
    
    # 检查Node.js版本
    node_version=$(node --version | cut -d'v' -f2 | cut -d'.' -f1)
    if [ "$node_version" -lt 18 ]; then
        log_warning "建议使用 Node.js 18 或更高版本"
    fi
    
    # 安装依赖
    if [ ! -d "node_modules" ]; then
        log_info "安装前端依赖..."
        npm install
    fi
    
    cd ..
}

# 启动后端服务
start_backend() {
    log_info "启动后端服务..."
    
    # 检查端口
    if ! check_port 8000; then
        log_error "后端端口 8000 已被占用，请先停止相关服务"
        exit 1
    fi
    
    cd backend
    source venv/bin/activate
    
    # 启动FastAPI服务
    log_info "启动 FastAPI 服务..."
    nohup uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload > ../logs/backend.log 2>&1 &
    echo $! > ../logs/backend.pid
    
    cd ..
    
    # 等待服务启动
    sleep 5
    
    # 检查服务状态
    if curl -s http://localhost:8000/health >/dev/null; then
        log_success "后端服务已启动 (http://localhost:8000)"
    else
        log_error "后端服务启动失败，请检查日志: logs/backend.log"
        exit 1
    fi
}

# 启动Celery服务
start_celery() {
    log_info "启动 Celery 异步任务服务..."
    
    cd backend
    source venv/bin/activate
    
    # 启动Celery Worker
    log_info "启动 Celery Worker..."
    nohup celery -A app.tasks.celery_app worker --loglevel=info > ../logs/celery.log 2>&1 &
    echo $! > ../logs/celery.pid
    
    # 启动Flower监控
    log_info "启动 Flower 监控..."
    nohup celery -A app.tasks.celery_app flower --port=5555 > ../logs/flower.log 2>&1 &
    echo $! > ../logs/flower.pid
    
    cd ..
    
    sleep 3
    log_success "Celery 服务已启动"
    log_info "Flower 监控地址: http://localhost:5555"
}

# 启动前端服务
start_frontend() {
    log_info "启动前端服务..."
    
    # 检查端口
    if ! check_port 3000; then
        log_error "前端端口 3000 已被占用，请先停止相关服务"
        exit 1
    fi
    
    cd frontend
    
    # 启动Vite开发服务器
    log_info "启动 Vite 开发服务器..."
    nohup npm run dev > ../logs/frontend.log 2>&1 &
    echo $! > ../logs/frontend.pid
    
    cd ..
    
    # 等待服务启动
    sleep 5
    
    log_success "前端服务已启动 (http://localhost:3000)"
}

# 显示服务状态
show_status() {
    log_success "🎉 开发环境启动完成！"
    echo ""
    echo "服务地址："
    echo "  前端应用: http://localhost:3000"
    echo "  后端API:  http://localhost:8000"
    echo "  API文档:  http://localhost:8000/docs"
    echo "  Flower:   http://localhost:5555"
    echo ""
    echo "日志文件："
    echo "  后端日志: logs/backend.log"
    echo "  前端日志: logs/frontend.log"
    echo "  Celery日志: logs/celery.log"
    echo ""
    echo "停止服务: ./scripts/stop-dev.sh"
}

# 主函数
main() {
    log_info "启动智能PPT生成系统开发环境..."
    
    # 检查必要命令
    check_command docker
    check_command docker-compose
    check_command python3
    check_command node
    check_command npm
    
    # 创建日志目录
    mkdir -p logs
    
    # 设置环境配置
    setup_env
    
    # 启动数据库服务
    start_database
    
    # 初始化环境
    init_backend
    init_frontend
    
    # 启动应用服务
    start_backend
    start_celery
    start_frontend
    
    # 显示状态
    show_status
}

# 运行主函数
main "$@"