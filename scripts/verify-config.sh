#!/bin/bash

# 智能PPT生成系统 - 配置验证脚本

set -e

# 颜色输出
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

main() {
    echo "🔍 验证智能PPT生成系统配置..."
    echo "=" * 50
    
    # 检查环境文件
    if [ -f ".env" ]; then
        log_success "找到主环境配置文件 (.env)"
        
        # 检查OpenAI API Key
        if grep -q "sk-proj-" .env; then
            log_success "OpenAI API Key 已配置"
        else
            log_warning "OpenAI API Key 未配置或格式不正确"
        fi
        
        # 检查关键配置项
        if grep -q "SECRET_KEY=" .env && ! grep -q "your-super-secret-key" .env; then
            log_success "应用密钥已设置"
        else
            log_warning "应用密钥需要配置"
        fi
        
    else
        log_warning "未找到 .env 文件，请运行: cp .env.example .env"
    fi
    
    # 检查前端环境文件
    if [ -f "frontend/.env" ]; then
        log_success "找到前端环境配置文件"
    else
        log_warning "未找到前端 .env 文件"
    fi
    
    # 检查项目结构
    if [ -d "backend" ] && [ -d "frontend" ] && [ -d "docker" ]; then
        log_success "项目目录结构正确"
    else
        log_warning "项目目录结构不完整"
    fi
    
    # 检查脚本权限
    if [ -x "scripts/setup.sh" ]; then
        log_success "初始化脚本有执行权限"
    else
        log_warning "需要设置脚本执行权限: chmod +x scripts/*.sh"
    fi
    
    echo ""
    echo "✅ 配置验证完成！"
    echo ""
    echo "📋 下一步操作："
    echo "1. 运行初始化脚本: ./scripts/setup.sh"
    echo "2. 启动开发环境: ./scripts/start-dev.sh"
    echo "3. 访问应用: http://localhost:3000"
    echo ""
    echo "📚 查看完整指南: cat QUICKSTART.md"
}

main "$@"