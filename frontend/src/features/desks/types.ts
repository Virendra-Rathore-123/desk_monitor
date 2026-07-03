export interface Desk {
  id: number
  desk_name: string
  camera_id: number
  camera_name: string
  polygon_coordinates: { x: number; y: number }[]
  status: 'active' | 'inactive'
}

export interface DeskFormData {
  desk_name: string
  camera_id: number
  polygon_coordinates: { x: number; y: number }[]
  status: 'active' | 'inactive'
}

export interface DeskAssignment {
  id: number
  employee_id: number
  employee_name: string
  desk_id: number
  desk_name: string
  active: boolean
}
