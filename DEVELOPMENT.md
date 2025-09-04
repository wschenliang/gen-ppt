# 智能PPT生成系统 - 开发指南

## 🚀 快速开始

### 环境要求

- **Python**: 3.11+
- **Node.js**: 18+
- **Docker**: 20.0+
- **Docker Compose**: 2.0+

### 一键初始化

```bash
# 克隆项目后执行
./scripts/setup.sh
```

这个脚本会自动完成：
- 检查系统要求
- 创建必要目录
- 设置环境配置文件
- 安装项目依赖
- 初始化数据库

### 配置环境变量

编辑 `.env` 文件，设置必要的配置：

```env
# 重要：设置OpenAI API密钥
OPENAI_API_KEY=your-openai-api-key-here

# 数据库配置（开发环境可使用默认值）
DATABASE_URL=mysql+asyncmy://gen_ppt_user:gen_ppt_pass_2024@localhost:3306/gen_ppt

# Redis配置（开发环境可使用默认值）
REDIS_URL=redis://localhost:6379/0
```

### 启动开发环境

```bash
# 启动所有服务（数据库、后端、前端）
./scripts/start-dev.sh

# 停止所有服务
./scripts/stop-dev.sh

# 停止服务并清理日志
./scripts/stop-dev.sh --clean
```

启动成功后访问：
- **前端应用**: http://localhost:3000
- **后端API**: http://localhost:8000
- **API文档**: http://localhost:8000/docs
- **Flower监控**: http://localhost:5555

## 📁 项目结构

```
gen-ppt/
├── backend/                 # 后端服务 (Python + FastAPI)
│   ├── app/                # 应用代码
│   │   ├── core/           # 核心配置
│   │   ├── models/         # 数据模型
│   │   ├── schemas/        # API模式
│   │   ├── services/       # 业务逻辑
│   │   ├── routes/         # 路由控制
│   │   └── utils/          # 工具函数
│   ├── migrations/         # 数据库迁移
│   └── tests/             # 测试文件
├── frontend/              # 前端应用 (Vue.js)
│   ├── src/              # 源代码
│   │   ├── components/   # 组件
│   │   ├── views/        # 页面
│   │   ├── store/        # 状态管理
│   │   ├── api/          # API接口
│   │   └── utils/        # 工具函数
│   └── public/           # 静态资源
├── docker/               # Docker配置
├── scripts/              # 开发脚本
└── docs/                 # 项目文档
```

## 🛠️ 开发工作流

### 后端开发

```bash
# 进入后端目录
cd backend

# 激活虚拟环境
source venv/bin/activate

# 安装新依赖后需要更新requirements.txt
pip freeze > requirements.txt

# 数据库迁移
alembic revision --autogenerate -m "描述变更"
alembic upgrade head

# 运行测试
pytest tests/

# 代码格式化
black app/
isort app/

# 类型检查
mypy app/

# 手动启动服务（调试模式）
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

### 前端开发

```bash
# 进入前端目录
cd frontend

# 安装新依赖
npm install <package-name>

# 运行测试
npm run test

# 代码检查
npm run lint

# 类型检查
npm run type-check

# 构建生产版本
npm run build

# 手动启动开发服务器
npm run dev
```

### 数据库操作

```bash
# 创建新的迁移文件
cd backend
source venv/bin/activate
alembic revision --autogenerate -m "添加新表"

# 应用迁移
alembic upgrade head

# 回滚迁移
alembic downgrade -1

# 查看迁移历史
alembic history
```

## 🐛 调试和日志

### 日志文件位置

```
logs/
├── backend.log      # 后端API日志
├── frontend.log     # 前端开发服务器日志
├── celery.log       # 异步任务日志
└── flower.log       # Flower监控日志
```

### 常用调试命令

```bash
# 查看后端日志
tail -f logs/backend.log

# 查看Celery任务日志
tail -f logs/celery.log

# 查看Docker容器日志
docker-compose -f docker/docker-compose.dev.yml logs -f mysql
docker-compose -f docker/docker-compose.dev.yml logs -f redis

# 连接到MySQL数据库
docker-compose -f docker/docker-compose.dev.yml exec mysql \
  mysql -u gen_ppt_user -p gen_ppt

# 连接到Redis
docker-compose -f docker/docker-compose.dev.yml exec redis redis-cli
```

## 🧪 测试

### 后端测试

```bash
cd backend
source venv/bin/activate

# 运行所有测试
pytest

# 运行特定测试文件
pytest tests/test_auth.py

# 运行测试并生成覆盖率报告
pytest --cov=app --cov-report=html

# 运行性能测试
pytest tests/performance/ -v
```

### 前端测试

```bash
cd frontend

# 运行单元测试
npm run test

# 运行E2E测试
npm run test:e2e

# 生成测试覆盖率报告
npm run test:coverage
```

## 📦 部署

### Docker部署

```bash
# 构建生产镜像
docker-compose -f docker/docker-compose.prod.yml build

# 启动生产环境
docker-compose -f docker/docker-compose.prod.yml up -d

# 查看服务状态
docker-compose -f docker/docker-compose.prod.yml ps
```

### 手动部署

```bash
# 构建前端
cd frontend
npm run build

# 启动后端生产服务
cd backend
source venv/bin/activate
gunicorn app.main:app -w 4 -k uvicorn.workers.UvicornWorker
```

## 🔧 常见问题

### 端口占用

如果遇到端口占用问题：

```bash
# 查找占用端口的进程
lsof -ti:3000  # 前端端口
lsof -ti:8000  # 后端端口

# 杀死进程
kill -9 <PID>
```

### 数据库连接问题

```bash
# 检查MySQL容器状态
docker-compose -f docker/docker-compose.dev.yml ps mysql

# 重启MySQL容器
docker-compose -f docker/docker-compose.dev.yml restart mysql

# 查看MySQL日志
docker-compose -f docker/docker-compose.dev.yml logs mysql
```

### Python依赖问题

```bash
# 清理pip缓存
pip cache purge

# 重新安装依赖
pip install --no-cache-dir -r requirements.txt

# 升级pip
pip install --upgrade pip
```

### Node.js依赖问题

```bash
# 清理npm缓存
npm cache clean --force

# 删除node_modules并重新安装
rm -rf node_modules package-lock.json
npm install
```

## 📝 代码规范

### Python代码规范

- 使用 **Black** 进行代码格式化
- 使用 **isort** 进行导入排序
- 使用 **flake8** 进行代码检查
- 使用 **mypy** 进行类型检查
- 遵循 **PEP 8** 编码规范

### JavaScript/TypeScript代码规范

- 使用 **ESLint** 进行代码检查
- 使用 **Prettier** 进行代码格式化
- 遵循 **Vue 3 Composition API** 最佳实践
- 使用 **TypeScript** 进行类型约束

### Git提交规范

使用约定式提交格式：

```
<type>(<scope>): <description>

[optional body]

[optional footer(s)]
```

类型说明：
- **feat**: 新功能
- **fix**: 修复问题
- **docs**: 文档变更
- **style**: 代码格式调整
- **refactor**: 代码重构
- **test**: 测试相关
- **chore**: 构建过程或辅助工具的变动

## 🤝 贡献指南

1. Fork 项目
2. 创建特性分支: `git checkout -b feature/amazing-feature`
3. 提交更改: `git commit -m 'feat: add amazing feature'`
4. 推送分支: `git push origin feature/amazing-feature`
5. 创建 Pull Request

## 📞 获取帮助

- 查看项目文档: `docs/` 目录
- 提交Issue: GitHub Issues
- API文档: http://localhost:8000/docs
- 项目Wiki: GitHub Wiki