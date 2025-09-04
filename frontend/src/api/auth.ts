// 认证相关 API

export interface LoginRequest {
  email: string
  password: string
}

export interface RegisterRequest {
  username: string
  email: string
  password: string
}

export interface User {
  id: number
  username: string
  email: string
  avatar?: string
  created_at: string
}

export interface LoginResponse {
  access_token: string
  refresh_token: string
  token_type: string
  expires_in: number
  user: User
}

// 模拟 API 调用（后续将连接到真实后端）
export const authApi = {
  login: async (data: LoginRequest): Promise<LoginResponse> => {
    // 模拟 API 调用
    return new Promise((resolve, reject) => {
      setTimeout(() => {
        if (data.email === 'test@example.com' && data.password === 'password') {
          resolve({
            access_token: 'mock_access_token',
            refresh_token: 'mock_refresh_token',
            token_type: 'Bearer',
            expires_in: 86400,
            user: {
              id: 1,
              username: '测试用户',
              email: 'test@example.com',
              created_at: new Date().toISOString()
            }
          })
        } else {
          reject(new Error('用户名或密码错误'))
        }
      }, 1000)
    })
  },

  register: async (data: RegisterRequest): Promise<LoginResponse> => {
    // 模拟 API 调用
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve({
          access_token: 'mock_access_token',
          refresh_token: 'mock_refresh_token',
          token_type: 'Bearer',
          expires_in: 86400,
          user: {
            id: 2,
            username: data.username,
            email: data.email,
            created_at: new Date().toISOString()
          }
        })
      }, 1000)
    })
  },

  logout: async (): Promise<void> => {
    // 模拟 API 调用
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve()
      }, 500)
    })
  },

  refreshToken: async (refreshToken: string): Promise<{ access_token: string; expires_in: number }> => {
    // 模拟 API 调用
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve({
          access_token: 'new_mock_access_token',
          expires_in: 86400
        })
      }, 500)
    })
  }
}