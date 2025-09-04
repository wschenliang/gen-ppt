#!/bin/bash

# 智能PPT生成系统 - 开发环境停止脚本

set -e

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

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

# 停止进程
stop_process() {
    local pid_file=$1
    local service_name=$2
    
    if [ -f "$pid_file" ]; then
        local pid=$(cat "$pid_file")
        if kill -0 "$pid" 2>/dev/null; then
            log_info "停止 $service_name (PID: $pid)"
            kill "$pid"
            sleep 2
            
            # 如果进程仍在运行，强制杀死
            if kill -0 "$pid" 2>/dev/null; then
                log_warning "强制停止 $service_name"
                kill -9 "$pid"
            fi
        fi
        rm -f "$pid_file"
        log_success "$service_name 已停止"
    else
        log_warning "$service_name PID文件不存在"
    fi
}

# 停止端口上的进程
stop_port() {
    local port=$1
    local service_name=$2
    
    local pid=$(lsof -ti:$port 2>/dev/null || true)
    if [ -n "$pid" ]; then
        log_info "停止端口 $port 上的 $service_name 服务"
        kill $pid 2>/dev/null || true
        sleep 2
        
        # 检查是否仍在运行
        pid=$(lsof -ti:$port 2>/dev/null || true)
        if [ -n "$pid" ]; then
            log_warning "强制停止端口 $port 上的服务"
            kill -9 $pid 2>/dev/null || true
        fi
        log_success "$service_name 服务已停止"
    fi
}

main() {
    log_info "停止智能PPT生成系统开发环境..."
    
    # 停止应用服务
    log_info "停止应用服务..."
    stop_process "logs/frontend.pid" "前端服务"
    stop_process "logs/backend.pid" "后端服务"
    stop_process "logs/celery.pid" "Celery Worker"
    stop_process "logs/flower.pid" "Flower 监控"
    
    # 停止端口上的服务（备用方案）
    stop_port 3000 "前端"
    stop_port 8000 "后端"
    stop_port 5555 "Flower"
    
    # 停止Docker容器
    log_info "停止Docker容器..."
    if docker-compose -f docker/docker-compose.dev.yml ps -q | grep -q .; then
        docker-compose -f docker/docker-compose.dev.yml down
        log_success "Docker容器已停止"
    else
        log_info "没有运行中的Docker容器"
    fi
    
    # 清理日志文件
    if [ "$1" = "--clean" ]; then
        log_info "清理日志文件..."
        rm -f logs/*.log
        rm -f logs/*.pid
        log_success "日志文件已清理"
    fi
    
    log_success "🛑 开发环境已停止"
    
    if [ "$1" != "--clean" ]; then
        echo ""
        echo "提示："
        echo "  - 使用 --clean 参数可清理日志文件"
        echo "  - 重新启动: ./scripts/start-dev.sh"
    fi
}

main "$@"