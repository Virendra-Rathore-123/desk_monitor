import api from '@/lib/api'
import type { Employee, EmployeeFormData } from './types'

function toFormData(data: EmployeeFormData): FormData {
  const formData = new FormData()
  formData.append('employee[name]', data.name)
  formData.append('employee[employee_id]', data.employee_id)
  formData.append('employee[email]', data.email)
  formData.append('employee[department]', data.department)
  if (data.photo) {
    formData.append('employee[photo]', data.photo)
  }
  return formData
}

export const employeesApi = {
  list: async () => {
    const { data } = await api.get<{ employees: Employee[] }>('/api/v1/employees')
    return data.employees
  },

  get: async (id: number) => {
    const { data } = await api.get<{ employee: Employee }>(`/api/v1/employees/${id}`)
    return data.employee
  },

  create: async (employee: EmployeeFormData) => {
    const { data } = await api.post<{ employee: Employee }>(
      '/api/v1/employees',
      toFormData(employee),
      { headers: { 'Content-Type': 'multipart/form-data' } }
    )
    return data.employee
  },

  update: async (id: number, employee: EmployeeFormData) => {
    const { data } = await api.patch<{ employee: Employee }>(
      `/api/v1/employees/${id}`,
      toFormData(employee),
      { headers: { 'Content-Type': 'multipart/form-data' } }
    )
    return data.employee
  },

  delete: async (id: number) => {
    await api.delete(`/api/v1/employees/${id}`)
  },
}
