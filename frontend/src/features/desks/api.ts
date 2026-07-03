import api from '@/lib/api'
import type { Desk, DeskAssignment, DeskFormData } from './types'

export const desksApi = {
  list: async () => {
    const { data } = await api.get<{ desks: Desk[] }>('/api/v1/desks')
    return data.desks
  },
  create: async (desk: DeskFormData) => {
    const { data } = await api.post<{ desk: Desk }>('/api/v1/desks', { desk })
    return data.desk
  },
  update: async (id: number, desk: DeskFormData) => {
    const { data } = await api.patch<{ desk: Desk }>(`/api/v1/desks/${id}`, { desk })
    return data.desk
  },
  delete: async (id: number) => {
    await api.delete(`/api/v1/desks/${id}`)
  },
}

export const deskAssignmentsApi = {
  list: async () => {
    const { data } = await api.get<{ desk_assignments: DeskAssignment[] }>('/api/v1/desk_assignments')
    return data.desk_assignments
  },
  create: async (employeeId: number, deskId: number) => {
    const { data } = await api.post<{ desk_assignment: DeskAssignment }>('/api/v1/desk_assignments', {
      desk_assignment: { employee_id: employeeId, desk_id: deskId },
    })
    return data.desk_assignment
  },
  remove: async (id: number) => {
    await api.delete(`/api/v1/desk_assignments/${id}`)
  },
}
