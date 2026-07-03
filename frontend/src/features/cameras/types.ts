export interface Camera {
  id: number
  name: string
  location: string
  rtsp_url: string
  status: 'online' | 'offline'
}

export interface CameraFormData {
  name: string
  location: string
  rtsp_url: string
  status: 'online' | 'offline'
}
