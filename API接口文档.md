# 智能生成PPT系统 - API接口文档

## 1. 接口概述

### 1.1 基本信息
- **API版本**: v1
- **基础URL**: `https://api.smartppt.com/v1`
- **协议**: HTTPS
- **数据格式**: JSON
- **字符编码**: UTF-8

### 1.2 认证方式
系统采用JWT Bearer Token认证方式，所有需要认证的接口都需要在请求头中包含：
```
Authorization: Bearer <jwt_token>
```

### 1.3 通用响应格式
```json
{
  "success": true,
  "data": {},
  "message": "操作成功",
  "code": 200,
  "timestamp": "2024-01-01T00:00:00Z",
  "trace_id": "uuid-string"
}
```

### 1.4 通用错误响应
```json
{
  "success": false,
  "error": {
    "code": "INVALID_REQUEST",
    "message": "请求参数无效",
    "details": {}
  },
  "timestamp": "2024-01-01T00:00:00Z",
  "trace_id": "uuid-string"
}
```

### 1.5 HTTP状态码
- `200` - 请求成功
- `201` - 资源创建成功
- `400` - 请求参数错误
- `401` - 未认证或认证失败
- `403` - 无权限访问
- `404` - 资源不存在
- `429` - 请求频率超限
- `500` - 服务器内部错误

## 2. 用户认证接口

### 2.1 用户注册
**接口地址**: `POST /auth/register`
**接口描述**: 用户注册接口

**请求参数**:
```json
{
  "username": "string",     // 用户名，3-50字符
  "email": "string",        // 邮箱地址
  "password": "string",     // 密码，8-128字符
  "nickname": "string"      // 昵称，可选
}
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "user_id": 123,
    "username": "testuser",
    "email": "test@example.com",
    "nickname": "测试用户",
    "created_at": "2024-01-01T00:00:00Z"
  },
  "message": "注册成功"
}
```

**错误码**:
- `USER_ALREADY_EXISTS` - 用户已存在
- `INVALID_EMAIL` - 邮箱格式无效
- `WEAK_PASSWORD` - 密码强度不够

### 2.2 用户登录
**接口地址**: `POST /auth/login`
**接口描述**: 用户登录接口

**请求参数**:
```json
{
  "username": "string",     // 用户名或邮箱
  "password": "string",     // 密码
  "remember_me": false      // 是否记住登录状态
}
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "bearer",
    "expires_in": 7200,
    "user": {
      "id": 123,
      "username": "testuser",
      "email": "test@example.com",
      "nickname": "测试用户",
      "is_premium": false
    }
  },
  "message": "登录成功"
}
```

**错误码**:
- `INVALID_CREDENTIALS` - 用户名或密码错误
- `ACCOUNT_DISABLED` - 账户已禁用
- `TOO_MANY_ATTEMPTS` - 登录尝试次数过多

### 2.3 刷新Token
**接口地址**: `POST /auth/refresh`
**接口描述**: 刷新访问令牌

**请求参数**:
```json
{
  "refresh_token": "string"
}
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expires_in": 7200
  }
}
```

### 2.4 用户登出
**接口地址**: `POST /auth/logout`
**接口描述**: 用户登出接口
**认证**: 必需

**响应示例**:
```json
{
  "success": true,
  "message": "登出成功"
}
```

## 3. 用户管理接口

### 3.1 获取用户信息
**接口地址**: `GET /users/profile`
**接口描述**: 获取当前用户信息
**认证**: 必需

**响应示例**:
```json
{
  "success": true,
  "data": {
    "id": 123,
    "username": "testuser",
    "email": "test@example.com",
    "nickname": "测试用户",
    "avatar_url": "https://example.com/avatar.jpg",
    "is_premium": false,
    "premium_expire_at": null,
    "created_at": "2024-01-01T00:00:00Z",
    "preferences": {
      "theme": "light",
      "language": "zh-CN",
      "default_style": "专业"
    }
  }
}
```

### 3.2 更新用户信息
**接口地址**: `PUT /users/profile`
**接口描述**: 更新用户信息
**认证**: 必需

**请求参数**:
```json
{
  "nickname": "string",          // 昵称，可选
  "avatar_url": "string",        // 头像URL，可选
  "preferences": {               // 用户偏好设置，可选
    "theme": "light|dark",
    "language": "zh-CN|en-US",
    "default_style": "简洁|专业|趣味"
  }
}
```

### 3.3 修改密码
**接口地址**: `PUT /users/password`
**接口描述**: 修改用户密码
**认证**: 必需

**请求参数**:
```json
{
  "old_password": "string",      // 旧密码
  "new_password": "string"       // 新密码
}
```

## 4. 文档管理接口

### 4.1 上传文档
**接口地址**: `POST /documents/upload`
**接口描述**: 上传文档文件
**认证**: 必需
**内容类型**: `multipart/form-data`

**请求参数**:
- `file`: 文档文件（支持PDF、Word、TXT、Markdown）
- `description`: 文档描述（可选）

**响应示例**:
```json
{
  "success": true,
  "data": {
    "document_id": "doc_123456",
    "original_filename": "example.pdf",
    "file_size": 1024000,
    "file_type": "pdf",
    "upload_url": "https://storage.example.com/documents/doc_123456.pdf",
    "parse_status": "pending"
  }
}
```

### 4.2 解析文档
**接口地址**: `POST /documents/{document_id}/parse`
**接口描述**: 解析文档内容
**认证**: 必需

**响应示例**:
```json
{
  "success": true,
  "data": {
    "task_id": "task_789012",
    "status": "processing"
  },
  "message": "文档解析任务已创建"
}
```

### 4.3 获取文档信息
**接口地址**: `GET /documents/{document_id}`
**接口描述**: 获取文档详细信息
**认证**: 必需

**响应示例**:
```json
{
  "success": true,
  "data": {
    "id": "doc_123456",
    "original_filename": "example.pdf",
    "file_size": 1024000,
    "file_type": "pdf",
    "parse_status": "completed",
    "parsed_content": "文档解析后的内容...",
    "content_summary": "文档内容摘要...",
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

### 4.4 获取用户文档列表
**接口地址**: `GET /documents`
**接口描述**: 获取用户上传的文档列表
**认证**: 必需

**查询参数**:
- `page`: 页码，默认1
- `size`: 每页数量，默认20，最大100
- `file_type`: 文件类型筛选（可选）
- `parse_status`: 解析状态筛选（可选）

**响应示例**:
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": "doc_123456",
        "original_filename": "example.pdf",
        "file_size": 1024000,
        "file_type": "pdf",
        "parse_status": "completed",
        "created_at": "2024-01-01T00:00:00Z"
      }
    ],
    "total": 10,
    "page": 1,
    "size": 20,
    "pages": 1
  }
}
```

### 4.5 删除文档
**接口地址**: `DELETE /documents/{document_id}`
**接口描述**: 删除文档
**认证**: 必需

**响应示例**:
```json
{
  "success": true,
  "message": "文档删除成功"
}
```

## 5. PPT项目管理接口

### 5.1 创建PPT项目
**接口地址**: `POST /projects`
**接口描述**: 创建新的PPT项目
**认证**: 必需

**请求参数**:
```json
{
  "title": "string",             // 项目标题
  "description": "string",       // 项目描述，可选
  "prompt": "string",            // 生成提示词
  "style": "简洁|专业|趣味",      // PPT风格
  "template_id": "string",       // 模板ID，可选
  "max_pages": 20,               // 最大页数，默认20
  "document_ids": ["string"]     // 关联的文档ID列表，可选
}
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "project_id": "proj_123456",
    "title": "我的PPT项目",
    "status": "draft",
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

### 5.2 开始生成PPT
**接口地址**: `POST /projects/{project_id}/generate`
**接口描述**: 开始生成PPT
**认证**: 必需

**响应示例**:
```json
{
  "success": true,
  "data": {
    "task_id": "task_789012",
    "project_id": "proj_123456",
    "status": "processing",
    "estimated_time": 300
  },
  "message": "PPT生成任务已开始"
}
```

### 5.3 获取项目信息
**接口地址**: `GET /projects/{project_id}`
**接口描述**: 获取项目详细信息
**认证**: 必需

**响应示例**:
```json
{
  "success": true,
  "data": {
    "id": "proj_123456",
    "title": "我的PPT项目",
    "description": "项目描述",
    "prompt": "生成提示词",
    "style": "专业",
    "status": "completed",
    "progress": 100,
    "actual_pages": 15,
    "file_path": "https://storage.example.com/ppt/proj_123456.pptx",
    "file_size": 2048000,
    "download_count": 5,
    "template": {
      "id": "tpl_001",
      "name": "专业商务模板"
    },
    "documents": [
      {
        "id": "doc_123456",
        "filename": "example.pdf"
      }
    ],
    "created_at": "2024-01-01T00:00:00Z",
    "completed_at": "2024-01-01T00:05:00Z"
  }
}
```

### 5.4 获取项目列表
**接口地址**: `GET /projects`
**接口描述**: 获取用户的项目列表
**认证**: 必需

**查询参数**:
- `page`: 页码，默认1
- `size`: 每页数量，默认20
- `status`: 状态筛选（可选）
- `style`: 风格筛选（可选）
- `sort`: 排序方式，默认created_at_desc

**响应示例**:
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": "proj_123456",
        "title": "我的PPT项目",
        "style": "专业",
        "status": "completed",
        "progress": 100,
        "actual_pages": 15,
        "created_at": "2024-01-01T00:00:00Z"
      }
    ],
    "total": 50,
    "page": 1,
    "size": 20,
    "pages": 3
  }
}
```

### 5.5 下载PPT
**接口地址**: `GET /projects/{project_id}/download`
**接口描述**: 下载生成的PPT文件
**认证**: 必需

**响应**: 直接返回文件流或重定向到下载链接

### 5.6 更新项目
**接口地址**: `PUT /projects/{project_id}`
**接口描述**: 更新项目信息
**认证**: 必需

**请求参数**:
```json
{
  "title": "string",           // 项目标题，可选
  "description": "string",     // 项目描述，可选
  "is_public": false          // 是否公开，可选
}
```

### 5.7 删除项目
**接口地址**: `DELETE /projects/{project_id}`
**接口描述**: 删除项目
**认证**: 必需

## 6. PPT模板接口

### 6.1 获取模板列表
**接口地址**: `GET /templates`
**接口描述**: 获取PPT模板列表

**查询参数**:
- `category`: 分类筛选（可选）
- `style`: 风格筛选（可选）
- `page`: 页码，默认1
- `size`: 每页数量，默认20

**响应示例**:
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": "tpl_001",
        "name": "专业商务模板",
        "category": "business",
        "style": "专业",
        "description": "适用于商务演示的专业风格模板",
        "preview_image": "https://example.com/preview.jpg",
        "usage_count": 1250
      }
    ],
    "total": 30,
    "page": 1,
    "size": 20
  }
}
```

### 6.2 获取模板详情
**接口地址**: `GET /templates/{template_id}`
**接口描述**: 获取模板详细信息

**响应示例**:
```json
{
  "success": true,
  "data": {
    "id": "tpl_001",
    "name": "专业商务模板",
    "category": "business",
    "style": "专业",
    "description": "适用于商务演示的专业风格模板",
    "preview_image": "https://example.com/preview.jpg",
    "theme_colors": ["#1f4e79", "#ffffff", "#f2f2f2"],
    "font_config": {
      "title_font": "Microsoft YaHei",
      "content_font": "Microsoft YaHei"
    },
    "layouts": [
      {
        "type": "title",
        "name": "标题页"
      },
      {
        "type": "content",
        "name": "内容页"
      }
    ],
    "usage_count": 1250,
    "created_at": "2024-01-01T00:00:00Z"
  }
}
```

### 6.3 上传自定义模板
**接口地址**: `POST /templates/upload`
**接口描述**: 上传自定义PPT模板
**认证**: 必需
**内容类型**: `multipart/form-data`

**请求参数**:
- `template_file`: PPT模板文件
- `name`: 模板名称
- `category`: 模板分类
- `style`: 模板风格
- `description`: 模板描述（可选）

## 7. 任务管理接口

### 7.1 获取任务状态
**接口地址**: `GET /tasks/{task_id}`
**接口描述**: 获取异步任务状态
**认证**: 必需

**响应示例**:
```json
{
  "success": true,
  "data": {
    "task_id": "task_789012",
    "status": "processing",
    "progress": 60,
    "total_steps": 5,
    "current_step": 3,
    "step_description": "正在生成PPT内容...",
    "estimated_remaining_time": 120,
    "started_at": "2024-01-01T00:00:00Z",
    "updated_at": "2024-01-01T00:02:00Z"
  }
}
```

**任务状态说明**:
- `PENDING`: 等待处理
- `PROCESSING`: 正在处理
- `SUCCESS`: 处理成功
- `FAILURE`: 处理失败
- `CANCELLED`: 任务取消

### 7.2 取消任务
**接口地址**: `POST /tasks/{task_id}/cancel`
**接口描述**: 取消正在执行的任务
**认证**: 必需

**响应示例**:
```json
{
  "success": true,
  "message": "任务取消成功"
}
```

### 7.3 获取用户任务列表
**接口地址**: `GET /tasks`
**接口描述**: 获取用户的任务列表
**认证**: 必需

**查询参数**:
- `status`: 任务状态筛选（可选）
- `task_type`: 任务类型筛选（可选）
- `page`: 页码，默认1
- `size`: 每页数量，默认20

## 8. 系统接口

### 8.1 系统健康检查
**接口地址**: `GET /health`
**接口描述**: 系统健康检查

**响应示例**:
```json
{
  "success": true,
  "data": {
    "status": "healthy",
    "version": "1.0.0",
    "timestamp": "2024-01-01T00:00:00Z",
    "services": {
      "database": "healthy",
      "redis": "healthy",
      "ai_service": "healthy",
      "file_storage": "healthy"
    }
  }
}
```

### 8.2 获取系统配置
**接口地址**: `GET /config`
**接口描述**: 获取公开的系统配置

**响应示例**:
```json
{
  "success": true,
  "data": {
    "max_file_size": 52428800,
    "max_ppt_pages": 100,
    "supported_file_types": ["pdf", "doc", "docx", "txt", "md"],
    "available_styles": ["简洁", "专业", "趣味"],
    "rate_limits": {
      "ppt_generation": {
        "free_user": 5,
        "premium_user": 50
      }
    }
  }
}
```

## 9. WebSocket接口

### 9.1 任务进度推送
**接口地址**: `ws://api.smartppt.com/ws/tasks/{task_id}`
**接口描述**: 实时接收任务进度更新
**认证**: 需要在连接时传递token参数

**消息格式**:
```json
{
  "type": "task_progress",
  "data": {
    "task_id": "task_789012",
    "status": "processing",
    "progress": 75,
    "step_description": "正在应用模板样式...",
    "timestamp": "2024-01-01T00:03:00Z"
  }
}
```

### 9.2 系统通知
**接口地址**: `ws://api.smartppt.com/ws/notifications`
**接口描述**: 接收系统通知
**认证**: 必需

**消息类型**:
- `task_completed`: 任务完成通知
- `task_failed`: 任务失败通知
- `system_maintenance`: 系统维护通知

## 10. 错误码说明

### 10.1 用户相关错误
| 错误码 | HTTP状态码 | 说明 |
|--------|-----------|------|
| USER_NOT_FOUND | 404 | 用户不存在 |
| USER_ALREADY_EXISTS | 400 | 用户已存在 |
| INVALID_CREDENTIALS | 401 | 用户名或密码错误 |
| ACCOUNT_DISABLED | 403 | 账户已禁用 |
| TOKEN_EXPIRED | 401 | 访问令牌已过期 |
| TOKEN_INVALID | 401 | 访问令牌无效 |

### 10.2 项目相关错误
| 错误码 | HTTP状态码 | 说明 |
|--------|-----------|------|
| PROJECT_NOT_FOUND | 404 | 项目不存在 |
| PROJECT_GENERATION_IN_PROGRESS | 400 | 项目正在生成中 |
| PROJECT_GENERATION_FAILED | 400 | 项目生成失败 |
| MAX_PROJECTS_EXCEEDED | 400 | 超过项目数量限制 |

### 10.3 文档相关错误
| 错误码 | HTTP状态码 | 说明 |
|--------|-----------|------|
| DOCUMENT_NOT_FOUND | 404 | 文档不存在 |
| UNSUPPORTED_FILE_TYPE | 400 | 不支持的文件类型 |
| FILE_TOO_LARGE | 400 | 文件大小超限 |
| DOCUMENT_PARSE_FAILED | 400 | 文档解析失败 |

### 10.4 模板相关错误
| 错误码 | HTTP状态码 | 说明 |
|--------|-----------|------|
| TEMPLATE_NOT_FOUND | 404 | 模板不存在 |
| TEMPLATE_INVALID | 400 | 模板格式无效 |

### 10.5 任务相关错误
| 错误码 | HTTP状态码 | 说明 |
|--------|-----------|------|
| TASK_NOT_FOUND | 404 | 任务不存在 |
| TASK_ALREADY_CANCELLED | 400 | 任务已取消 |
| TASK_CANNOT_CANCEL | 400 | 任务无法取消 |

### 10.6 系统相关错误
| 错误码 | HTTP状态码 | 说明 |
|--------|-----------|------|
| RATE_LIMIT_EXCEEDED | 429 | 请求频率超限 |
| SYSTEM_MAINTENANCE | 503 | 系统维护中 |
| AI_SERVICE_UNAVAILABLE | 503 | AI服务不可用 |
| STORAGE_SERVICE_UNAVAILABLE | 503 | 存储服务不可用 |

## 11. 接口调用示例

### 11.1 完整的PPT生成流程
```javascript
// 1. 用户登录
const loginResponse = await fetch('/api/v1/auth/login', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    username: 'testuser',
    password: 'password123'
  })
});
const { access_token } = await loginResponse.json();

// 2. 上传文档
const formData = new FormData();
formData.append('file', fileInput.files[0]);
const uploadResponse = await fetch('/api/v1/documents/upload', {
  method: 'POST',
  headers: { 'Authorization': `Bearer ${access_token}` },
  body: formData
});
const { document_id } = await uploadResponse.json();

// 3. 创建PPT项目
const projectResponse = await fetch('/api/v1/projects', {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${access_token}`,
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    title: '我的演示文稿',
    prompt: '创建一份关于人工智能发展的专业PPT',
    style: '专业',
    template_id: 'tpl_001',
    document_ids: [document_id]
  })
});
const { project_id } = await projectResponse.json();

// 4. 开始生成PPT
const generateResponse = await fetch(`/api/v1/projects/${project_id}/generate`, {
  method: 'POST',
  headers: { 'Authorization': `Bearer ${access_token}` }
});
const { task_id } = await generateResponse.json();

// 5. 监听任务进度
const ws = new WebSocket(`ws://api.smartppt.com/ws/tasks/${task_id}?token=${access_token}`);
ws.onmessage = (event) => {
  const data = JSON.parse(event.data);
  console.log('任务进度:', data.progress + '%');
  if (data.status === 'SUCCESS') {
    console.log('PPT生成完成！');
    // 下载PPT文件
    window.open(`/api/v1/projects/${project_id}/download`);
  }
};
```

### 11.2 Python调用示例
```python
import requests
import json

class SmartPPTClient:
    def __init__(self, base_url, access_token=None):
        self.base_url = base_url.rstrip('/')
        self.access_token = access_token
        self.session = requests.Session()
        
    def set_token(self, token):
        self.access_token = token
        self.session.headers.update({'Authorization': f'Bearer {token}'})
    
    def login(self, username, password):
        response = self.session.post(f'{self.base_url}/auth/login', json={
            'username': username,
            'password': password
        })
        data = response.json()
        if data['success']:
            self.set_token(data['data']['access_token'])
            return data['data']
        raise Exception(data['error']['message'])
    
    def upload_document(self, file_path):
        with open(file_path, 'rb') as f:
            files = {'file': f}
            response = self.session.post(f'{self.base_url}/documents/upload', files=files)
        data = response.json()
        if data['success']:
            return data['data']['document_id']
        raise Exception(data['error']['message'])
    
    def create_project(self, title, prompt, style='专业', template_id=None, document_ids=None):
        payload = {
            'title': title,
            'prompt': prompt,
            'style': style
        }
        if template_id:
            payload['template_id'] = template_id
        if document_ids:
            payload['document_ids'] = document_ids
            
        response = self.session.post(f'{self.base_url}/projects', json=payload)
        data = response.json()
        if data['success']:
            return data['data']['project_id']
        raise Exception(data['error']['message'])
    
    def start_generation(self, project_id):
        response = self.session.post(f'{self.base_url}/projects/{project_id}/generate')
        data = response.json()
        if data['success']:
            return data['data']['task_id']
        raise Exception(data['error']['message'])
    
    def get_task_status(self, task_id):
        response = self.session.get(f'{self.base_url}/tasks/{task_id}')
        data = response.json()
        if data['success']:
            return data['data']
        raise Exception(data['error']['message'])

# 使用示例
client = SmartPPTClient('https://api.smartppt.com/v1')
client.login('testuser', 'password123')

# 上传文档
doc_id = client.upload_document('presentation_materials.pdf')

# 创建项目
project_id = client.create_project(
    title='AI发展趋势分析',
    prompt='基于上传的文档创建一份关于AI发展趋势的专业PPT',
    style='专业',
    document_ids=[doc_id]
)

# 开始生成
task_id = client.start_generation(project_id)

# 监控进度
import time
while True:
    status = client.get_task_status(task_id)
    print(f"进度: {status['progress']}% - {status['step_description']}")
    
    if status['status'] == 'SUCCESS':
        print("PPT生成完成！")
        break
    elif status['status'] == 'FAILURE':
        print(f"生成失败: {status.get('error_message', '未知错误')}")
        break
    
    time.sleep(2)
```

## 12. API版本控制和兼容性

### 12.1 版本控制策略
- API版本通过URL路径控制：`/v1/`, `/v2/`
- 向后兼容性保证：旧版本API在新版本发布后至少维护6个月
- 废弃通知：通过响应头`X-API-Deprecation-Warning`提前通知

### 12.2 迁移指南
新版本发布时会提供详细的迁移指南，包括：
- 接口变更列表
- 请求/响应格式变化
- 新增功能说明
- 代码示例对比

## 13. 接口性能和限制

### 13.1 请求频率限制
| 用户类型 | 限制类型 | 限制值 |
|---------|----------|--------|
| 免费用户 | 每分钟API调用 | 60次 |
| 免费用户 | 每日PPT生成 | 5个 |
| 付费用户 | 每分钟API调用 | 600次 |
| 付费用户 | 每日PPT生成 | 100个 |

### 13.2 响应时间标准
- 简单查询接口：< 200ms
- 复杂查询接口：< 500ms
- 文件上传接口：< 5s
- PPT生成接口：< 60s

这份API文档涵盖了智能PPT生成系统的所有核心接口，为前端开发和第三方集成提供了完整的技术参考。