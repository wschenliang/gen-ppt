#!/bin/bash

# 智能PPT生成系统 - 环境初始化脚本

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

# 检查系统要求
check_requirements() {
    log_info "检查系统要求..."
    
    # 检查操作系统
    if [[ "$OSTYPE" == "darwin"* ]]; then
        OS="macOS"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        OS="Linux"
    else
        log_error "不支持的操作系统: $OSTYPE"
        exit 1
    fi
    
    log_info "操作系统: $OS"
    
    # 检查必要工具
    local missing_tools=()
    
    if ! command -v git &> /dev/null; then
        missing_tools+=("git")
    fi
    
    if ! command -v docker &> /dev/null; then
        missing_tools+=("docker")
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        missing_tools+=("docker-compose")
    fi
    
    if ! command -v python3 &> /dev/null; then
        missing_tools+=("python3")
    fi
    
    if ! command -v node &> /dev/null; then
        missing_tools+=("node")
    fi
    
    if ! command -v npm &> /dev/null; then
        missing_tools+=("npm")
    fi
    
    if [ ${#missing_tools[@]} -gt 0 ]; then
        log_error "缺少必要工具: ${missing_tools[*]}"
        echo ""
        echo "请先安装以下工具："
        for tool in "${missing_tools[@]}"; do
            echo "  - $tool"
        done
        echo ""
        
        if [[ "$OS" == "macOS" ]]; then
            echo "macOS 安装建议："
            echo "  1. 安装 Homebrew: /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
            echo "  2. 安装工具: brew install git docker docker-compose python node npm"
        elif [[ "$OS" == "Linux" ]]; then
            echo "Linux 安装建议："
            echo "  Ubuntu/Debian: sudo apt-get install git docker docker-compose python3 nodejs npm"
            echo "  CentOS/RHEL:   sudo yum install git docker docker-compose python3 nodejs npm"
        fi
        
        exit 1
    fi
    
    log_success "系统要求检查通过"
}

# 检查版本
check_versions() {
    log_info "检查工具版本..."
    
    # Python版本
    python_version=$(python3 --version | cut -d' ' -f2)
    log_info "Python: $python_version"
    
    if ! python3 -c "import sys; exit(0 if sys.version_info >= (3, 11) else 1)" 2>/dev/null; then
        log_warning "建议使用 Python 3.11 或更高版本 (当前: $python_version)"
    fi
    
    # Node.js版本
    node_version=$(node --version)
    log_info "Node.js: $node_version"
    
    node_major=$(echo $node_version | cut -d'v' -f2 | cut -d'.' -f1)
    if [ "$node_major" -lt 18 ]; then
        log_warning "建议使用 Node.js 18 或更高版本 (当前: $node_version)"
    fi
    
    # Docker版本
    docker_version=$(docker --version | cut -d' ' -f3 | cut -d',' -f1)
    log_info "Docker: $docker_version"
    
    log_success "版本检查完成"
}

# 创建目录结构
create_directories() {
    log_info "创建项目目录..."
    
    # 创建必要目录
    mkdir -p logs
    mkdir -p backend/uploads
    mkdir -p backend/generated
    mkdir -p backend/logs
    mkdir -p tests/integration
    mkdir -p tests/e2e
    
    log_success "目录创建完成"
}

# 设置环境文件
setup_environment() {
    log_info "设置环境配置..."
    
    # 复制环境文件
    if [ ! -f ".env" ]; then
        cp .env.example .env
        log_info "已创建 .env 文件"
    fi
    
    if [ ! -f "frontend/.env" ]; then
        cp frontend/.env.example frontend/.env
        log_info "已创建前端 .env 文件"
    fi
    
    # 生成随机密钥
    if [[ "$OSTYPE" == "darwin"* ]]; then
        SECRET_KEY=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-32)
        JWT_SECRET_KEY=$(openssl rand -base64 32 | tr -d "=+/" | cut -c1-32)
    else
        SECRET_KEY=$(head /dev/urandom | tr -dc A-Za-z0-9 | head -c 32)
        JWT_SECRET_KEY=$(head /dev/urandom | tr -dc A-Za-z0-9 | head -c 32)
    fi
    
    # 更新密钥
    sed -i.bak "s/SECRET_KEY=.*/SECRET_KEY=$SECRET_KEY/" .env
    sed -i.bak "s/JWT_SECRET_KEY=.*/JWT_SECRET_KEY=$JWT_SECRET_KEY/" .env
    rm -f .env.bak
    
    log_success "环境配置完成"
}

# 设置文件权限
setup_permissions() {
    log_info "设置文件权限..."
    
    # 设置脚本执行权限
    chmod +x scripts/*.sh
    
    # 设置目录权限
    chmod -R 755 backend/uploads
    chmod -R 755 backend/generated
    chmod -R 755 logs
    
    log_success "文件权限设置完成"
}

# 初始化Git仓库
init_git() {
    if [ ! -d ".git" ]; then
        log_info "初始化Git仓库..."
        git init
        git add .
        git commit -m "初始化智能PPT生成系统项目"
        log_success "Git仓库初始化完成"
    else
        log_info "Git仓库已存在"
    fi
}

# 安装依赖
install_dependencies() {
    log_info "安装项目依赖..."
    
    # 后端依赖
    log_info "安装后端依赖..."
    cd backend
    
    if [ ! -d "venv" ]; then
        python3 -m venv venv
    fi
    
    source venv/bin/activate
    pip install --upgrade pip
    pip install -r requirements-dev.txt
    
    cd ..
    
    # 前端依赖
    log_info "安装前端依赖..."
    cd frontend
    npm install
    cd ..
    
    log_success "依赖安装完成"
}

# 验证安装
verify_installation() {
    log_info "验证安装..."
    
    # 检查后端依赖
    cd backend
    source venv/bin/activate
    if python -c "import fastapi, sqlalchemy, redis" 2>/dev/null; then
        log_success "后端依赖验证通过"
    else
        log_error "后端依赖验证失败"
        exit 1
    fi
    cd ..
    
    # 检查前端依赖
    cd frontend
    if [ -d "node_modules" ] && [ -f "node_modules/.package-lock.json" ]; then
        log_success "前端依赖验证通过"
    else
        log_error "前端依赖验证失败"
        exit 1
    fi
    cd ..
    
    log_success "安装验证完成"
}

# 显示后续步骤
show_next_steps() {
    log_success "🎉 环境初始化完成！"
    echo ""
    echo "后续步骤："
    echo "  1. 编辑 .env 文件，配置 OpenAI API Key 等必要参数"
    echo "  2. 启动开发环境: ./scripts/start-dev.sh"
    echo "  3. 访问应用: http://localhost:3000"
    echo ""
    echo "常用命令："
    echo "  - 启动开发环境: ./scripts/start-dev.sh"
    echo "  - 停止开发环境: ./scripts/stop-dev.sh"
    echo "  - 构建生产镜像: ./scripts/build.sh"
    echo "  - 运行测试: ./scripts/test.sh"
    echo ""
    echo "文档地址："
    echo "  - API文档: http://localhost:8000/docs"
    echo "  - 项目文档: 查看 docs/ 目录"
}

# 主函数
main() {
    log_info "开始初始化智能PPT生成系统开发环境..."
    echo ""
    
    check_requirements
    check_versions
    create_directories
    setup_environment
    setup_permissions
    init_git
    install_dependencies
    verify_installation
    show_next_steps
}

main "$@"