import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { authApi } from '@/api/auth'
import { userApi } from '@/api/user'
import type { User, LoginCredentials, RegisterData } from '@/types/user'
import { ElMessage } from 'element-plus'
import Cookies from 'js-cookie'

export const useUserStore = defineStore('user', () => {
  // 状态
  const userInfo = ref<User | null>(null)
  const token = ref<string>('')
  const isLoading = ref(false)

  // 计算属性
  const isAuthenticated = computed(() => !!token.value)
  const username = computed(() => userInfo.value?.username || '')
  const nickname = computed(() => userInfo.value?.nickname || userInfo.value?.username || '')
  const isPremium = computed(() => userInfo.value?.is_premium || false)

  // 初始化用户状态
  const initUserState = () => {
    const savedToken = Cookies.get('token')
    if (savedToken) {
      token.value = savedToken
      // 获取用户信息
      getCurrentUser()
    }
  }

  // 用户登录
  const login = async (credentials: LoginCredentials) => {
    try {
      isLoading.value = true
      const response = await authApi.login(credentials)
      
      token.value = response.access_token
      userInfo.value = response.user
      
      // 保存token到cookie
      const expireDays = credentials.remember_me ? 7 : 1
      Cookies.set('token', response.access_token, { expires: expireDays })
      
      ElMessage.success('登录成功')
      return response
    } catch (error: any) {
      ElMessage.error(error.message || '登录失败')
      throw error
    } finally {
      isLoading.value = false
    }
  }

  // 用户注册
  const register = async (data: RegisterData) => {
    try {
      isLoading.value = true
      const response = await authApi.register(data)
      
      ElMessage.success('注册成功，请登录')
      return response
    } catch (error: any) {
      ElMessage.error(error.message || '注册失败')
      throw error
    } finally {
      isLoading.value = false
    }
  }

  // 获取当前用户信息
  const getCurrentUser = async () => {
    try {
      const user = await userApi.getCurrentUser()
      userInfo.value = user
      return user
    } catch (error: any) {
      // 如果获取用户信息失败，清除认证状态
      logout()
      throw error
    }
  }

  // 更新用户信息
  const updateProfile = async (data: Partial<User>) => {
    try {
      isLoading.value = true
      const updatedUser = await userApi.updateProfile(data)
      userInfo.value = { ...userInfo.value, ...updatedUser }
      
      ElMessage.success('个人信息更新成功')
      return updatedUser
    } catch (error: any) {
      ElMessage.error(error.message || '更新失败')
      throw error
    } finally {
      isLoading.value = false
    }
  }

  // 修改密码
  const changePassword = async (oldPassword: string, newPassword: string) => {
    try {
      isLoading.value = true
      await userApi.changePassword({ old_password: oldPassword, new_password: newPassword })
      
      ElMessage.success('密码修改成功')
    } catch (error: any) {
      ElMessage.error(error.message || '密码修改失败')
      throw error
    } finally {
      isLoading.value = false
    }
  }

  // 用户登出
  const logout = async (showMessage = true) => {
    try {
      if (token.value) {
        await authApi.logout()
      }
    } catch (error) {
      // 登出接口失败不影响本地清除状态
      console.warn('登出接口调用失败:', error)
    } finally {
      // 清除本地状态
      token.value = ''
      userInfo.value = null
      Cookies.remove('token')
      
      if (showMessage) {
        ElMessage.success('已退出登录')
      }
    }
  }

  // 刷新token
  const refreshToken = async () => {
    try {
      const response = await authApi.refreshToken()
      token.value = response.access_token
      
      // 更新cookie
      Cookies.set('token', response.access_token, { expires: 1 })
      
      return response.access_token
    } catch (error) {
      // 刷新失败，清除认证状态
      logout(false)
      throw error
    }
  }

  return {
    // 状态
    userInfo: readonly(userInfo),
    token: readonly(token),
    isLoading: readonly(isLoading),
    
    // 计算属性
    isAuthenticated,
    username,
    nickname,
    isPremium,
    
    // 方法
    initUserState,
    login,
    register,
    getCurrentUser,
    updateProfile,
    changePassword,
    logout,
    refreshToken
  }
})