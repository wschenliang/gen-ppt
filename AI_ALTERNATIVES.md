# AI服务替代方案

## 🇨🇳 国内AI服务提供商

### 1. 智谱AI (ChatGLM)
- **官网**: https://open.bigmodel.cn
- **模型**: GLM-4, GLM-3-Turbo
- **优势**: 中文支持好，价格便宜
- **价格**: ¥0.1/千tokens (约为OpenAI的1/10)
- **申请**: 实名认证后可获得免费额度

```python
# 配置示例
ZHIPU_API_KEY=your-zhipu-api-key
AI_SERVICE_PROVIDER=zhipu
```

### 2. 百度文心一言
- **官网**: https://cloud.baidu.com/product/wenxinworkshop
- **模型**: ERNIE-Bot, ERNIE-Bot-turbo
- **优势**: 企业级服务，稳定性好
- **价格**: ¥0.008/千tokens
- **申请**: 百度云账户 + 实名认证

```python
# 配置示例
BAIDU_API_KEY=your-baidu-api-key
BAIDU_SECRET_KEY=your-baidu-secret-key
AI_SERVICE_PROVIDER=baidu
```

### 3. 阿里通义千问
- **官网**: https://dashscope.aliyun.com
- **模型**: Qwen-Max, Qwen-Plus
- **优势**: 阿里云生态，集成方便
- **价格**: ¥0.02/千tokens
- **申请**: 阿里云账户

```python
# 配置示例
DASHSCOPE_API_KEY=your-dashscope-api-key
AI_SERVICE_PROVIDER=qwen
```

### 4. 腾讯混元
- **官网**: https://cloud.tencent.com/product/hunyuan
- **模型**: 混元大模型
- **优势**: 腾讯云服务，企业支持
- **价格**: ¥0.01/千tokens
- **申请**: 腾讯云账户

## 🌏 国际替代方案

### 1. Anthropic Claude
- **官网**: https://console.anthropic.com
- **模型**: Claude-3, Claude-2
- **优势**: 安全性好，长文本处理强
- **价格**: 与OpenAI相近

### 2. Google Gemini
- **官网**: https://makersuite.google.com
- **模型**: Gemini Pro
- **优势**: Google生态，多模态
- **价格**: 有免费额度

### 3. Cohere
- **官网**: https://cohere.com
- **模型**: Command, Generate
- **优势**: 企业级NLP解决方案
- **价格**: 按使用量计费

## 🆓 免费/开源方案

### 1. Ollama (本地部署)
- **官网**: https://ollama.ai
- **模型**: Llama2, Mistral, CodeLlama等
- **优势**: 完全免费，数据隐私
- **要求**: 需要较好的硬件配置

```bash
# 安装Ollama
curl -fsSL https://ollama.ai/install.sh | sh

# 下载模型
ollama pull llama2
ollama pull mistral

# 启动API服务
ollama serve
```

### 2. Hugging Face Transformers
- **优势**: 开源模型丰富
- **要求**: 需要GPU加速
- **适合**: 研究和小规模应用

## 📝 项目适配指南

项目已预留多AI服务商支持，在 `backend/app/core/config.py` 中配置：

```python
# AI服务配置
AI_SERVICE_PROVIDER=openai  # openai, zhipu, baidu, qwen等
OPENAI_API_KEY=your-key
ZHIPU_API_KEY=your-key
BAIDU_API_KEY=your-key
```

对应的服务实现在 `backend/app/services/ai/` 目录下。

## 💰 成本对比

| 服务商 | 中文模型价格 | 英文模型价格 | 免费额度 |
|--------|-------------|-------------|----------|
| OpenAI GPT-4 | $0.06/1K | $0.06/1K | $5 |
| 智谱GLM-4 | ¥0.1/1K | ¥0.1/1K | ¥18 |
| 百度文心 | ¥0.008/1K | ¥0.012/1K | ¥500 |
| 阿里通义 | ¥0.02/1K | ¥0.02/1K | ¥500 |

## 🚀 推荐方案

**开发测试阶段：**
1. 智谱AI - 免费额度充足，中文效果好
2. 百度文心 - 价格便宜，稳定性好

**生产环境：**
1. OpenAI GPT-4 - 效果最佳（如可访问）
2. 智谱GLM-4 - 性价比高，中文优秀
3. 多服务商混合 - 提高可用性