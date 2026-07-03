import api from '@/lib/api'
import type { LoginCredentials, LoginResponse, MeResponse } from './types'

export const authApi = {
  login: async (credentials: LoginCredentials) => {
    const { data } = await api.post<LoginResponse>('/api/v1/auth/login', {
      admin: credentials,
    })
    return data
  },

  logout: async () => {
    await api.delete('/api/v1/auth/logout')
  },

  me: async () => {
    const { data } = await api.get<MeResponse>('/api/v1/auth/me')
    return data
  },
}
