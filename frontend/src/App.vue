<template>
  <div id="app" class="app">
    <RouterView />
  </div>
</template>

<script setup lang="ts">
import { onMounted } from 'vue'
import { useUserStore } from '@/store/modules/user'

// 初始化用户状态
const userStore = useUserStore()

onMounted(() => {
  // 尝试从本地存储恢复用户登录状态
  userStore.initUserState()
})
</script>

<style lang="scss">
@use "@/assets/styles/variables.scss" as *;

#app {
  height: 100vh;
  font-family: 'Helvetica Neue', Helvetica, 'PingFang SC', 'Hiragino Sans GB', 'Microsoft YaHei',
    '微软雅黑', Arial, sans-serif;
}

// Element Plus 样式覆盖
.el-message-box {
  border-radius: 8px;
}

.el-button {
  border-radius: 6px;
}

.el-card {
  border-radius: 8px;
}
</style>