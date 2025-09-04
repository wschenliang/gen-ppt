<template>
  <div class="home">
    <el-container>
      <el-header>
        <div class="header-content">
          <h1>🎯 智能PPT生成系统</h1>
          <p>基于AI的智能PPT内容生成平台</p>
        </div>
      </el-header>
      
      <el-main>
        <div class="welcome-section">
          <el-row :gutter="24">
            <el-col :xs="24" :md="8">
              <el-card class="feature-card">
                <div class="feature-icon">📝</div>
                <h3>文档上传</h3>
                <p>支持 PDF、Word、TXT 等格式文档上传，AI 智能分析内容</p>
              </el-card>
            </el-col>
            
            <el-col :xs="24" :md="8">
              <el-card class="feature-card">
                <div class="feature-icon">🎨</div>
                <h3>多样式选择</h3>
                <p>提供简洁、专业、趣味等多种 PPT 样式，满足不同场景需求</p>
              </el-card>
            </el-col>
            
            <el-col :xs="24" :md="8">
              <el-card class="feature-card">
                <div class="feature-icon">⚡</div>
                <h3>快速生成</h3>
                <p>基于智谱 AI 强大能力，1-2 分钟快速生成高质量 PPT</p>
              </el-card>
            </el-col>
          </el-row>
          
          <div class="action-section">
            <el-button type="primary" size="large" @click="startCreating">
              开始创建 PPT
            </el-button>
          </div>
        </div>
      </el-main>
    </el-container>
  </div>
</template>

<script setup lang="ts">
const startCreating = () => {
  // 跳转到创建页面的逻辑
  alert('PPT 创建功能即将开放！')
}
</script>

<style lang="scss" scoped>
.home {
  min-height: 100vh;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.el-header {
  background: transparent;
  text-align: center;
  padding: 60px 0 40px;
  
  .header-content {
    color: white;
    
    h1 {
      font-size: 3rem;
      margin-bottom: 10px;
      font-weight: 600;
    }
    
    p {
      font-size: 1.2rem;
      opacity: 0.9;
    }
  }
}

.el-main {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 20px 60px;
}

.welcome-section {
  .el-row {
    margin-bottom: 60px;
  }
  
  .feature-card {
    text-align: center;
    padding: 30px 20px;
    height: 200px;
    transition: all 0.3s ease;
    
    &:hover {
      transform: translateY(-5px);
      box-shadow: 0 8px 30px rgba(0, 0, 0, 0.15);
    }
    
    .feature-icon {
      font-size: 3rem;
      margin-bottom: 20px;
    }
    
    h3 {
      font-size: 1.3rem;
      margin-bottom: 15px;
      color: #333;
    }
    
    p {
      color: #666;
      line-height: 1.6;
    }
  }
}

.action-section {
  text-align: center;
  
  .el-button {
    padding: 15px 40px;
    font-size: 1.1rem;
    font-weight: 600;
  }
}

@media (max-width: 768px) {
  .el-header .header-content h1 {
    font-size: 2rem;
  }
  
  .feature-card {
    margin-bottom: 20px;
  }
}
</style>