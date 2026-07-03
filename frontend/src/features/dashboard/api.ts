import api from '@/lib/api'

export interface DashboardStats {
  total_employees: number
  present_employees: number
  away_employees: number
  cameras: number
  recent_notifications: Notification[]
}

export interface Notification {
  id: number
  message: string
  notification_type: string
  created_at: string
}

export const dashboardApi = {
  get: async () => {
    const { data } = await api.get<DashboardStats>('/api/v1/dashboard')
    return data
  },
}
