export interface Camera {
  id: number
  name: string
  location: string
  rtsp_url: string
  status: 'online' | 'offline'
  video_filename?: string | null
}

export interface CameraFormData {
  name: string
  location: string
  rtsp_url: string
  status: 'online' | 'offline'
  video?: File | null
}
