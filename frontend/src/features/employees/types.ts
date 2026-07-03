export interface Employee {
  id: number
  name: string
  employee_id: string
  email: string
  department: string
  photo_url: string | null
}

export interface EmployeeFormData {
  name: string
  employee_id: string
  email: string
  department: string
  photo?: File | null
}
