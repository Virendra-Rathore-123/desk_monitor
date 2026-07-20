import api from '@/lib/api'
import type { Camera, CameraFormData } from './types'

export const camerasApi = {
  list: async () => {
    const { data } = await api.get<{ cameras: Camera[] }>('/api/v1/cameras')
    return data.cameras
  },

  create: async (camera: CameraFormData) => {
    const formData = new FormData()
    formData.append('camera[name]', camera.name)
    formData.append('camera[location]', camera.location)
    formData.append('camera[status]', camera.status)
    if (camera.video) {
      formData.append('camera[video]', camera.video)
      formData.append('camera[rtsp_url]', 'file_upload')
    } else {
      formData.append('camera[rtsp_url]', camera.rtsp_url)
    }

    const { data } = await api.post<{ camera: Camera }>('/api/v1/cameras', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    })
    return data.camera
  },

  update: async (id: number, camera: CameraFormData) => {
    const formData = new FormData()
    formData.append('camera[name]', camera.name)
    formData.append('camera[location]', camera.location)
    formData.append('camera[status]', camera.status)
    if (camera.video) {
      formData.append('camera[video]', camera.video)
      formData.append('camera[rtsp_url]', 'file_upload')
    } else {
      formData.append('camera[rtsp_url]', camera.rtsp_url)
    }

    const { data } = await api.patch<{ camera: Camera }>(`/api/v1/cameras/${id}`, formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    })
    return data.camera
  },

  delete: async (id: number) => {
    await api.delete(`/api/v1/cameras/${id}`)
  },
}
