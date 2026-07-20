import { useEffect, useRef, useState } from 'react'
import api from '@/lib/api'
import { Button } from '@/components/ui/button'

export type PolygonPoint = { x: number; y: number }

const DISPLAY_WIDTH = 640

interface PolygonDrawerProps {
  cameraId: number
  value: PolygonPoint[]
  onChange: (points: PolygonPoint[]) => void
}

export function PolygonDrawer({ cameraId, value, onChange }: PolygonDrawerProps) {
  const canvasRef = useRef<HTMLCanvasElement>(null)
  const imageRef = useRef<HTMLImageElement | null>(null)
  const [loaded, setLoaded] = useState(false)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    if (!cameraId) return

    let objectUrl: string | null = null
    let active = true

    const load = async () => {
      setLoaded(false)
      setError(null)

      try {
        const { data } = await api.get(`/api/v1/cameras/${cameraId}/snapshot`, {
          responseType: 'blob',
        })
        if (!active) return

        objectUrl = URL.createObjectURL(data)
        const image = new Image()
        image.onload = () => {
          if (!active) return
          imageRef.current = image
          setLoaded(true)
        }
        image.onerror = () => {
          if (!active) return
          setError('Failed to load camera image')
        }
        image.src = objectUrl
      } catch {
        if (!active) return
        setError('Camera unavailable — start detection service (./run.sh)')
      }
    }

    load()

    return () => {
      active = false
      if (objectUrl) URL.revokeObjectURL(objectUrl)
    }
  }, [cameraId])

  useEffect(() => {
    const canvas = canvasRef.current
    const image = imageRef.current
    if (!canvas || !image || !loaded) return

    const scale = DISPLAY_WIDTH / image.naturalWidth
    const height = Math.round(image.naturalHeight * scale)
    canvas.width = DISPLAY_WIDTH
    canvas.height = height

    const ctx = canvas.getContext('2d')
    if (!ctx) return

    ctx.drawImage(image, 0, 0, DISPLAY_WIDTH, height)

    if (value.length > 0) {
      ctx.fillStyle = 'rgba(34, 197, 94, 0.25)'
      ctx.strokeStyle = 'rgb(34, 197, 94)'
      ctx.lineWidth = 2
      ctx.beginPath()
      value.forEach((point, index) => {
        const x = point.x * scale
        const y = point.y * scale
        if (index === 0) ctx.moveTo(x, y)
        else ctx.lineTo(x, y)
      })
      if (value.length >= 3) ctx.closePath()
      if (value.length >= 3) ctx.fill()
      ctx.stroke()

      value.forEach((point) => {
        ctx.beginPath()
        ctx.arc(point.x * scale, point.y * scale, 5, 0, Math.PI * 2)
        ctx.fillStyle = 'rgb(34, 197, 94)'
        ctx.fill()
        ctx.strokeStyle = 'white'
        ctx.lineWidth = 1
        ctx.stroke()
      })
    }
  }, [loaded, value])

  const handleClick = (event: React.MouseEvent<HTMLCanvasElement>) => {
    const image = imageRef.current
    const canvas = canvasRef.current
    if (!image || !canvas) return

    const rect = canvas.getBoundingClientRect()
    const scale = DISPLAY_WIDTH / image.naturalWidth
    const x = Math.round((event.clientX - rect.left) / scale)
    const y = Math.round((event.clientY - rect.top) / scale)
    onChange([...value, { x, y }])
  }

  if (!cameraId) {
    return <p className="text-sm text-muted-foreground">Select a camera to draw the desk area.</p>
  }

  if (error) {
    return (
      <div className="rounded-md border border-dashed border-border bg-muted/30 p-6 text-center text-sm text-muted-foreground">
        {error}
      </div>
    )
  }

  return (
    <div className="space-y-3">
      <canvas
        ref={canvasRef}
        onClick={handleClick}
        className="max-w-full cursor-crosshair rounded-md border border-border"
      />
      <div className="flex flex-wrap gap-2">
        <Button type="button" variant="outline" size="sm" onClick={() => onChange(value.slice(0, -1))} disabled={value.length === 0}>
          Undo point
        </Button>
        <Button type="button" variant="outline" size="sm" onClick={() => onChange([])} disabled={value.length === 0}>
          Clear
        </Button>
      </div>
      <p className="text-xs text-muted-foreground">
        Click on the image to mark desk corners ({value.length} points
        {value.length < 3 ? ', need at least 3' : ', polygon ready'}).
      </p>
    </div>
  )
}
