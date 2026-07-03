import api from '@/lib/api'
import type { Camera, CameraFormData } from './types'

export const camerasApi = {
  list: async () => {
    const { data } = await api.get<{ cameras: Camera[] }>('/api/v1/cameras')
    return data.cameras
  },

  create: async (camera: CameraFormData) => {
    const { data } = await api.post<{ camera: Camera }>('/api/v1/cameras', { camera })
    return data.camera
  },

  update: async (id: number, camera: CameraFormData) => {
    const { data } = await api.patch<{ camera: Camera }>(`/api/v1/cameras/${id}`, { camera })
    return data.camera
  },

  delete: async (id: number) => {
    await api.delete(`/api/v1/cameras/${id}`)
  },
}
