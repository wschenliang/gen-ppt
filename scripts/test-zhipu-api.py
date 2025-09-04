#!/usr/bin/env python3
"""
智谱AI API连接测试脚本
用于验证智谱AI API Key是否正确配置
"""

import os
import sys
from dotenv import load_dotenv

# 加载环境变量
load_dotenv()

def test_zhipu_api():
    """测试智谱AI API连接"""
    try:
        from zhipuai import ZhipuAI
        
        # 获取API Key
        api_key = os.getenv('ZHIPU_API_KEY')
        if not api_key:
            print("❌ 未找到ZHIPU_API_KEY环境变量")
            print("请在.env文件中设置：ZHIPU_API_KEY=your-api-key")
            return False
        
        if api_key == 'your-zhipu-api-key':
            print("❌ 请替换.env中的智谱AI Key为真实密钥")
            return False
        
        # 初始化智谱AI客户端
        client = ZhipuAI(api_key=api_key)
        
        print("🔍 正在测试智谱AI API连接...")
        print(f"📝 API Key: {api_key[:20]}...")
        
        # 测试不同模型
        models_to_test = ['glm-4-flash', 'glm-4']
        
        for model in models_to_test:
            try:
                print(f"\n🧪 测试模型: {model}")
                
                # 发送测试请求
                response = client.chat.completions.create(
                    model=model,
                    messages=[
                        {"role": "user", "content": "请回复：测试成功"}
                    ],
                    max_tokens=20
                )
                
                print(f"✅ {model} 连接成功！")
                print(f"📝 响应: {response.choices[0].message.content.strip()}")
                
                # 显示使用统计
                usage = response.usage
                print(f"🔢 Token使用: 输入{usage.prompt_tokens}, 输出{usage.completion_tokens}, 总计{usage.total_tokens}")
                
            except Exception as model_error:
                print(f"❌ {model} 测试失败: {model_error}")
                continue
        
        # 测试PPT生成相关的提示词
        print(f"\n🎯 测试PPT生成场景...")
        try:
            response = client.chat.completions.create(
                model='glm-4-flash',
                messages=[
                    {"role": "user", "content": "请为'人工智能发展趋势'这个主题生成一个PPT大纲，包含5个要点"}
                ],
                max_tokens=200
            )
            
            print("✅ PPT生成场景测试成功！")
            print(f"📝 生成的大纲:\n{response.choices[0].message.content}")
            
        except Exception as e:
            print(f"❌ PPT场景测试失败: {e}")
        
        return True
        
    except ImportError:
        print("❌ 未安装zhipuai库")
        print("请运行: pip install zhipuai")
        return False
    
    except Exception as e:
        print(f"❌ 智谱AI API连接失败: {e}")
        return False

def show_zhipu_info():
    """显示智谱AI服务信息"""
    print("\n📊 智谱AI服务信息:")
    print("  🏢 提供商: 智谱AI (清华技术成果转化)")
    print("  🌐 官网: https://open.bigmodel.cn")
    print("  💰 免费额度: ¥18")
    print("  🎯 优势: 中文理解优秀，价格便宜")
    print("  📋 可用模型:")
    print("    - glm-4: 最新版本，能力最强")
    print("    - glm-4-flash: 快速版本，适合测试")
    print("    - glm-3-turbo: 经济版本")

def main():
    print("🚀 智谱AI API连接测试工具")
    print("=" * 50)
    
    # 检查环境文件
    if not os.path.exists('.env'):
        print("❌ 未找到.env文件")
        print("请先确保.env文件存在并包含ZHIPU_API_KEY配置")
        return
    
    # 测试智谱AI API
    success = test_zhipu_api()
    
    # 显示服务信息
    show_zhipu_info()
    
    if success:
        print(f"\n✅ 智谱AI配置成功！")
        print("🎉 你的智能PPT生成系统现在可以使用了！")
        print("\n📋 下一步操作:")
        print("  1. 运行初始化脚本: ./scripts/setup.sh")
        print("  2. 启动开发环境: ./scripts/start-dev.sh")
        print("  3. 访问前端: http://localhost:3000")
        print("  4. 查看API文档: http://localhost:8000/docs")
    else:
        print(f"\n❌ 智谱AI配置失败")
        print("请检查API Key是否正确，或查看错误信息")

if __name__ == "__main__":
    main()