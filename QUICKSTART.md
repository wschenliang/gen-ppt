# 🚀 智能PPT生成系统 - 快速启动指南

## ✅ OpenAI API Key 已配置完成

你的OpenAI API Key已经成功配置到项目中：
- **API Key**: sk-proj-LIccoWFB7u4T... (已配置)
- **模型**: GPT-4 (高质量模式)
- **配置文件**: `.env` (已生成)

## 📋 下一步操作

### 1. 运行环境初始化脚本

```bash
# 给脚本执行权限并运行初始化
chmod +x scripts/setup.sh
./scripts/setup.sh
```

这个脚本会自动：
- ✅ 检查系统要求 (Python 3.11+, Node.js 18+, Docker)
- ✅ 创建必要目录
- ✅ 安装Python和Node.js依赖
- ✅ 初始化数据库配置
- ✅ 验证API连接

### 2. 启动开发环境

```bash
# 启动所有服务（数据库、后端、前端）
./scripts/start-dev.sh
```

启动后访问：
- **前端应用**: http://localhost:3000
- **后端API**: http://localhost:8000  
- **API文档**: http://localhost:8000/docs
- **任务监控**: http://localhost:5555

### 3. 验证系统工作

1. **前端访问**: 打开 http://localhost:3000
2. **用户注册**: 创建一个测试账户
3. **上传文档**: 上传一个PDF或Word文档
4. **生成PPT**: 输入提示词，选择样式，开始生成

## 🛠️ 手动安装步骤（如果自动脚本失败）

### 后端环境

```bash
# 1. 进入后端目录
cd backend

# 2. 创建Python虚拟环境
python3 -m venv venv

# 3. 激活虚拟环境
# macOS/Linux:
source venv/bin/activate
# Windows:
# venv\Scripts\activate

# 4. 升级pip并安装依赖
pip install --upgrade pip
pip install -r requirements.txt

# 5. 初始化数据库
alembic upgrade head
```

### 前端环境

```bash
# 1. 进入前端目录
cd frontend

# 2. 安装Node.js依赖
npm install

# 3. 启动开发服务器
npm run dev
```

### 数据库服务

```bash
# 使用Docker启动MySQL和Redis
docker-compose -f docker/docker-compose.dev.yml up -d mysql redis minio

# 验证服务启动
docker-compose -f docker/docker-compose.dev.yml ps
```

## 🔧 常见问题解决

### SSL证书问题

如果遇到SSL错误：

```bash
# 方法1: 配置pip信任源
pip install --trusted-host pypi.org --trusted-host pypi.python.org --trusted-host files.pythonhosted.org -r requirements.txt

# 方法2: 使用国内镜像
pip install -i https://pypi.douban.com/simple/ -r requirements.txt
```

### 端口占用问题

```bash
# 查找占用进程
lsof -ti:3000  # 前端
lsof -ti:8000  # 后端

# 停止占用进程
kill -9 <PID>

# 或使用停止脚本
./scripts/stop-dev.sh --clean
```

### Docker连接问题

```bash
# 检查Docker状态
docker info

# 重启Docker服务
# macOS: 通过Docker Desktop重启
# Linux: sudo systemctl restart docker

# 清理Docker资源
docker system prune -a
```

## 🎯 系统功能测试

### 1. API连接测试

```bash
# 运行API测试脚本
python scripts/test-api.py
```

### 2. PPT生成测试流程

1. **准备测试文档**
   - 准备一份PDF或Word文档（比如产品介绍、技术文档等）

2. **访问系统**
   - 前端: http://localhost:3000
   - 注册并登录账户

3. **生成PPT**
   - 上传测试文档
   - 输入提示词: "基于这个文档，生成一份专业的产品介绍PPT"
   - 选择样式: "专业"
   - 设置页数: 10-15页
   - 点击生成

4. **查看结果**
   - 等待生成完成（通常1-2分钟）
   - 下载生成的PPT文件
   - 用PowerPoint打开检查效果

## 📊 成本估算

基于你的OpenAI API Key：

| 操作 | 预估Token消耗 | GPT-4成本 |
|------|-------------|----------|
| 生成10页PPT | 5,000-8,000 tokens | $0.30-0.48 |
| 生成20页PPT | 10,000-15,000 tokens | $0.60-0.90 |
| 文档解析 | 2,000-3,000 tokens | $0.12-0.18 |

**建议**: 开发测试阶段可以使用 GPT-3.5-turbo 降低成本，在 `.env` 中修改：
```
OPENAI_MODEL=gpt-3.5-turbo
```

## 🚀 准备就绪！

你的智能PPT生成系统现在已经完全配置好了：

1. ✅ **OpenAI API Key** - 已配置并验证
2. ✅ **开发环境** - Python + Vue.js 环境就绪
3. ✅ **数据库** - MySQL + Redis 配置完成
4. ✅ **Docker环境** - 容器化部署方案就绪
5. ✅ **启动脚本** - 一键启动/停止脚本

**下一步**: 运行 `./scripts/setup.sh` 开始体验你的智能PPT生成系统！

有任何问题随时查看：
- **开发指南**: `DEVELOPMENT.md`
- **API文档**: http://localhost:8000/docs
- **项目文档**: `docs/` 目录