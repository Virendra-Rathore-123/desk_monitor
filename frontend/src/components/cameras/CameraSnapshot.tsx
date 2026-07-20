import { useEffect, useState } from 'react'
import api from '@/lib/api'

interface CameraSnapshotProps {
  cameraId: number
  live?: boolean
  intervalMs?: number
  className?: string
  onLoad?: (naturalWidth: number, naturalHeight: number) => void
}

export function CameraSnapshot({
  cameraId,
  live = true,
  intervalMs = 3000,
  className,
  onLoad,
}: CameraSnapshotProps) {
  const [src, setSrc] = useState<string | null>(null)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    if (!cameraId) return

    let active = true
    let objectUrl: string | null = null

    const load = async () => {
      try {
        const { data } = await api.get(`/api/v1/cameras/${cameraId}/snapshot`, {
          responseType: 'blob',
        })
        if (!active) return

        const url = URL.createObjectURL(data)
        if (objectUrl) URL.revokeObjectURL(objectUrl)
        objectUrl = url
        setSrc(url)
        setError(null)
      } catch {
        if (!active) return
        setError('Camera unavailable — start detection service (./run.sh)')
        setSrc(null)
      }
    }

    load()
    if (!live) {
      return () => {
        active = false
        if (objectUrl) URL.revokeObjectURL(objectUrl)
      }
    }

    const timer = window.setInterval(load, intervalMs)
    return () => {
      active = false
      window.clearInterval(timer)
      if (objectUrl) URL.revokeObjectURL(objectUrl)
    }
  }, [cameraId, live, intervalMs])

  if (error) {
    return (
      <div className={`rounded-md border border-dashed border-border bg-muted/30 p-6 text-center text-sm text-muted-foreground ${className ?? ''}`}>
        {error}
      </div>
    )
  }

  if (!src) {
    return (
      <div className={`flex items-center justify-center rounded-md border border-border bg-muted/20 p-8 text-sm text-muted-foreground ${className ?? ''}`}>
        Loading camera...
      </div>
    )
  }

  return (
    <img
      src={src}
      alt="Camera snapshot"
      className={className}
      onLoad={(event) => onLoad?.(event.currentTarget.naturalWidth, event.currentTarget.naturalHeight)}
    />
  )
}
