# 智能生成PPT系统

基于Python + Vue.js的智能PPT生成平台，结合AI技术自动生成专业演示文稿。

## 项目结构

```
gen-ppt/
├── backend/                 # 后端服务
│   ├── app/                # 应用代码
│   │   ├── core/           # 核心配置
│   │   ├── models/         # 数据模型
│   │   ├── schemas/        # API模式
│   │   ├── services/       # 业务逻辑
│   │   ├── routes/         # 路由控制
│   │   └── utils/          # 工具函数
│   ├── migrations/         # 数据库迁移
│   ├── tests/             # 测试文件
│   └── scripts/           # 脚本文件
├── frontend/              # 前端应用
│   ├── src/              # 源代码
│   │   ├── components/   # 组件
│   │   ├── views/        # 页面
│   │   ├── store/        # 状态管理
│   │   ├── api/          # API接口
│   │   ├── utils/        # 工具函数
│   │   └── assets/       # 静态资源
│   ├── public/           # 公共文件
│   └── tests/            # 测试文件
├── docker/               # Docker配置
├── scripts/              # 部署脚本
├── docs/                 # 项目文档
└── tests/                # 集成测试
```

## 快速开始

### 环境要求

- Python 3.11+
- Node.js 18+
- MySQL 8.0+
- Redis 6.0+
- Docker & Docker Compose

### 本地开发

1. **克隆项目**
```bash
git clone <repository-url>
cd gen-ppt
```

2. **启动开发环境**
```bash
# 使用Docker Compose一键启动
docker-compose -f docker/docker-compose.dev.yml up -d

# 或手动启动各服务
./scripts/start-dev.sh
```

3. **访问应用**
- 前端: http://localhost:3000
- 后端API: http://localhost:8000
- API文档: http://localhost:8000/docs

### 生产部署

```bash
# 构建和部署
./scripts/deploy.sh
```

## 技术栈

### 后端
- **框架**: FastAPI 0.104+
- **数据库**: MySQL 8.0 + SQLAlchemy 2.0
- **缓存**: Redis 6.0
- **异步任务**: Celery 5.3
- **AI服务**: OpenAI GPT API

### 前端
- **框架**: Vue 3.4 + TypeScript
- **构建工具**: Vite 4.0
- **UI框架**: Element Plus 2.4
- **状态管理**: Pinia 2.1

### 基础设施
- **容器化**: Docker + Docker Compose
- **反向代理**: Nginx
- **监控**: Prometheus + Grafana

## 开发指南

### 后端开发
```bash
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

### 前端开发
```bash
cd frontend
npm install
npm run dev
```

### 数据库迁移
```bash
cd backend
alembic upgrade head
```

## API文档

项目提供完整的API文档，包含所有接口的详细说明和示例。
- 在线文档: http://localhost:8000/docs
- 接口文档: [API接口文档.md](./API接口文档.md)

## 贡献指南

1. Fork 项目
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送分支 (`git push origin feature/AmazingFeature`)
5. 创建 Pull Request

## 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情

## 联系方式

如有问题或建议，请通过以下方式联系：
- 项目Issues: [GitHub Issues](https://github.com/your-repo/gen-ppt/issues)
- 邮箱: contact@yourproject.com