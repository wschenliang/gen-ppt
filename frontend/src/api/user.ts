// 用户相关 API

import type { User } from './auth'

export interface UpdateUserRequest {
  username?: string
  avatar?: string
}

// 用户 API
export const userApi = {
  getUserInfo: async (): Promise<User> => {
    // 模拟 API 调用
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve({
          id: 1,
          username: '测试用户',
          email: 'test@example.com',
          avatar: '',
          created_at: new Date().toISOString()
        })
      }, 500)
    })
  },

  updateUserInfo: async (data: UpdateUserRequest): Promise<User> => {
    // 模拟 API 调用
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve({
          id: 1,
          username: data.username || '测试用户',
          email: 'test@example.com',
          avatar: data.avatar || '',
          created_at: new Date().toISOString()
        })
      }, 500)
    })
  },

  updatePassword: async (oldPassword: string, newPassword: string): Promise<void> => {
    // 模拟 API 调用
    return new Promise((resolve, reject) => {
      setTimeout(() => {
        if (oldPassword === 'password') {
          resolve()
        } else {
          reject(new Error('原密码错误'))
        }
      }, 500)
    })
  }
}