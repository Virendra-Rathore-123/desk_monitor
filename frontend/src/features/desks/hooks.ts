import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { desksApi, deskAssignmentsApi } from './api'
import type { DeskFormData } from './types'

export const deskKeys = { all: ['desks'] as const, assignments: ['desk_assignments'] as const }

export function useDesks() {
  return useQuery({ queryKey: deskKeys.all, queryFn: desksApi.list })
}

export function useDeskAssignments() {
  return useQuery({ queryKey: deskKeys.assignments, queryFn: deskAssignmentsApi.list })
}

export function useCreateDesk() {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: (data: DeskFormData) => desksApi.create(data),
    onSuccess: () => qc.invalidateQueries({ queryKey: deskKeys.all }),
  })
}

export function useDeleteDesk() {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: (id: number) => desksApi.delete(id),
    onSuccess: () => qc.invalidateQueries({ queryKey: deskKeys.all }),
  })
}

export function useAssignDesk() {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: ({ employeeId, deskId }: { employeeId: number; deskId: number }) =>
      deskAssignmentsApi.create(employeeId, deskId),
    onSuccess: () => qc.invalidateQueries({ queryKey: deskKeys.assignments }),
  })
}
