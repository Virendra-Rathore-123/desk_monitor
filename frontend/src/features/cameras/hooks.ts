import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query'
import { camerasApi } from './api'
import type { CameraFormData } from './types'

export const cameraKeys = { all: ['cameras'] as const }

export function useCameras() {
  return useQuery({ queryKey: cameraKeys.all, queryFn: camerasApi.list })
}

export function useCreateCamera() {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: (data: CameraFormData) => camerasApi.create(data),
    onSuccess: () => qc.invalidateQueries({ queryKey: cameraKeys.all }),
  })
}

export function useUpdateCamera(id: number) {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: (data: CameraFormData) => camerasApi.update(id, data),
    onSuccess: () => qc.invalidateQueries({ queryKey: cameraKeys.all }),
  })
}

export function useDeleteCamera() {
  const qc = useQueryClient()
  return useMutation({
    mutationFn: (id: number) => camerasApi.delete(id),
    onSuccess: () => qc.invalidateQueries({ queryKey: cameraKeys.all }),
  })
}
