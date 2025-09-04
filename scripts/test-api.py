#!/usr/bin/env python3
"""
OpenAI API连接测试脚本
用于验证API Key是否正确配置
"""

import os
import sys
from dotenv import load_dotenv

# 加载环境变量
load_dotenv()

def test_openai_api():
    """测试OpenAI API连接"""
    try:
        import openai
        
        # 获取API Key
        api_key = os.getenv('OPENAI_API_KEY')
        if not api_key:
            print("❌ 未找到OPENAI_API_KEY环境变量")
            print("请在.env文件中设置：OPENAI_API_KEY=your-api-key")
            return False
        
        if api_key == 'your-openai-api-key-here':
            print("❌ 请替换.env中的API Key为真实密钥")
            return False
        
        # 初始化OpenAI客户端
        client = openai.OpenAI(api_key=api_key)
        
        print("🔍 正在测试OpenAI API连接...")
        
        # 发送测试请求
        response = client.chat.completions.create(
            model="gpt-3.5-turbo",
            messages=[
                {"role": "user", "content": "Hello, this is a test message."}
            ],
            max_tokens=10
        )
        
        print("✅ OpenAI API连接成功！")
        print(f"📝 测试响应: {response.choices[0].message.content.strip()}")
        
        # 显示账户信息
        try:
            # 注意：这个API在新版本中可能不可用
            print("💰 正在获取账户信息...")
            # subscription = client.subscription.retrieve()
            # print(f"账户类型: {subscription.get('plan', {}).get('title', 'Unknown')}")
        except Exception as e:
            print(f"⚠️  无法获取账户信息: {e}")
        
        return True
        
    except ImportError:
        print("❌ 未安装openai库")
        print("请运行: pip install openai")
        return False
    
    except openai.AuthenticationError:
        print("❌ API Key认证失败")
        print("请检查API Key是否正确")
        return False
    
    except openai.RateLimitError:
        print("❌ API请求频率超限")
        print("请稍后再试或检查账户余额")
        return False
    
    except openai.APIError as e:
        print(f"❌ OpenAI API错误: {e}")
        return False
    
    except Exception as e:
        print(f"❌ 未知错误: {e}")
        return False

def test_alternative_apis():
    """测试国内AI服务API"""
    print("\n🌏 测试国内AI服务...")
    
    # 测试智谱AI
    zhipu_key = os.getenv('ZHIPU_API_KEY')
    if zhipu_key and zhipu_key != 'your-zhipu-api-key':
        try:
            import zhipuai
            zhipuai.api_key = zhipu_key
            
            response = zhipuai.model_api.invoke(
                model="chatglm_pro",
                prompt="你好，这是一个测试消息",
                max_tokens=10
            )
            print("✅ 智谱AI API连接成功！")
        except Exception as e:
            print(f"❌ 智谱AI连接失败: {e}")
    
    # 可以继续添加其他AI服务的测试...

def main():
    print("🚀 AI API连接测试工具")
    print("=" * 50)
    
    # 检查环境文件
    if not os.path.exists('.env'):
        print("❌ 未找到.env文件")
        print("请先复制.env.example为.env并配置API Key")
        return
    
    # 测试OpenAI API
    success = test_openai_api()
    
    # 测试替代API
    test_alternative_apis()
    
    if success:
        print("\n✅ API测试完成，可以开始使用系统！")
        print("运行以下命令启动开发环境：")
        print("./scripts/start-dev.sh")
    else:
        print("\n❌ API测试失败，请检查配置后重试")
        print("\n💡 如果无法获取OpenAI API Key，可以考虑使用国内替代方案：")
        print("查看 AI_ALTERNATIVES.md 文件了解详情")

if __name__ == "__main__":
    main()