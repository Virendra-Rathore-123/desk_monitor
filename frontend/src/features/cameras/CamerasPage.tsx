import { Fragment, useState } from 'react'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { z } from 'zod'
import { Camera, Eye, EyeOff, Pencil, Plus, Trash2 } from 'lucide-react'
import { useCameras, useCreateCamera, useDeleteCamera, useUpdateCamera } from './hooks'
import { CameraSnapshot } from '@/components/cameras/CameraSnapshot'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import type { Camera as CameraType } from './types'

const schema = z.object({
  name: z.string().min(1, 'Name is required'),
  location: z.string().min(1, 'Location is required'),
  source_type: z.enum(['rtsp', 'video']),
  rtsp_url: z.string().optional(),
  status: z.enum(['online', 'offline']),
}).refine((data) => {
  if (data.source_type === 'rtsp' && !data.rtsp_url) {
    return false
  }
  return true
}, {
  message: 'RTSP URL is required for live streams',
  path: ['rtsp_url'],
})

function CameraForm({
  initial,
  onSubmit,
  onCancel,
  isSubmitting,
}: {
  initial?: CameraType
  onSubmit: (data: any) => Promise<void>
  onCancel: () => void
  isSubmitting?: boolean
}) {
  const [videoFile, setVideoFile] = useState<File | null>(null)
  
  const defaultSourceType = initial?.video_filename ? 'video' : 'rtsp'
  const defaultRtspUrl = initial?.video_filename ? '' : (initial?.rtsp_url ?? '')

  const { register, handleSubmit, watch, formState: { errors } } = useForm<any>({
    resolver: zodResolver(schema),
    defaultValues: {
      name: initial?.name ?? '',
      location: initial?.location ?? '',
      source_type: defaultSourceType,
      rtsp_url: defaultRtspUrl,
      status: initial?.status ?? 'online',
    },
  })

  const sourceType = watch('source_type')

  const handleFormSubmit = (data: any) => {
    if (data.source_type === 'video' && !initial?.video_filename && !videoFile) {
      alert('Please select a video file to upload.')
      return
    }
    onSubmit({
      ...data,
      video: data.source_type === 'video' ? videoFile : null,
    })
  }

  return (
    <form onSubmit={handleSubmit(handleFormSubmit)} className="space-y-4">
      <div className="space-y-2">
        <label className="text-sm font-medium">Name</label>
        <Input {...register('name')} />
        {errors.name && <p className="text-sm text-destructive">{errors.name.message}</p>}
      </div>
      <div className="space-y-2">
        <label className="text-sm font-medium">Location</label>
        <Input {...register('location')} />
        {errors.location && <p className="text-sm text-destructive">{errors.location.message}</p>}
      </div>

      <div className="space-y-2">
        <label className="text-sm font-medium block">Source Type</label>
        <div className="flex gap-4">
          <label className="flex items-center gap-2 text-sm font-normal cursor-pointer">
            <input type="radio" value="rtsp" {...register('source_type')} />
            Live RTSP Stream
          </label>
          <label className="flex items-center gap-2 text-sm font-normal cursor-pointer">
            <input type="radio" value="video" {...register('source_type')} />
            Recorded Video File (Testing)
          </label>
        </div>
      </div>

      {sourceType === 'rtsp' ? (
        <div className="space-y-2">
          <label className="text-sm font-medium">RTSP URL</label>
          <Input {...register('rtsp_url')} placeholder="rtsp://..." />
          {errors.rtsp_url && <p className="text-sm text-destructive">{errors.rtsp_url.message}</p>}
        </div>
      ) : (
        <div className="space-y-2">
          <label className="text-sm font-medium">Recorded Video File</label>
          <input
            type="file"
            accept="video/*"
            className="flex h-10 w-full rounded-md border border-border bg-card px-3 py-1.5 text-sm file:border-0 file:bg-transparent file:text-sm file:font-medium"
            onChange={(e) => setVideoFile(e.target.files?.[0] || null)}
          />
          {initial?.video_filename && !videoFile && (
            <p className="text-xs text-muted-foreground mt-1">
              Current video: <span className="font-semibold">{initial.video_filename}</span> (leave empty to keep)
            </p>
          )}
          {!initial?.video_filename && !videoFile && (
            <p className="text-xs text-destructive mt-1">Please select a video file</p>
          )}
        </div>
      )}

      <div className="space-y-2">
        <label className="text-sm font-medium">Status</label>
        <select {...register('status')} className="flex h-10 w-full rounded-md border border-border bg-card px-3 text-sm">
          <option value="online">Online</option>
          <option value="offline">Offline</option>
        </select>
      </div>
      <div className="flex justify-end gap-2">
        <Button type="button" variant="outline" onClick={onCancel}>Cancel</Button>
        <Button type="submit" disabled={isSubmitting}>{isSubmitting ? 'Saving...' : 'Save'}</Button>
      </div>
    </form>
  )
}

export function CamerasPage() {
  const { data: cameras, isLoading, error } = useCameras()
  const createCamera = useCreateCamera()
  const deleteCamera = useDeleteCamera()
  const [showForm, setShowForm] = useState(false)
  const [editing, setEditing] = useState<CameraType | null>(null)
  const [previewId, setPreviewId] = useState<number | null>(null)
  const updateCamera = useUpdateCamera(editing?.id ?? 0)

  if (isLoading) {
    return <div className="flex justify-center py-12"><div className="h-8 w-8 animate-spin rounded-full border-4 border-primary border-t-transparent" /></div>
  }

  if (error) {
    return <Card><CardContent className="py-8 text-center text-destructive">Failed to load cameras.</CardContent></Card>
  }

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-2"><Camera className="h-6 w-6" /><h2 className="text-2xl font-semibold">Cameras</h2></div>
        <Button onClick={() => { setEditing(null); setShowForm(true) }}><Plus className="mr-2 h-4 w-4" />Add Camera</Button>
      </div>

      {showForm && !editing && (
        <Card><CardHeader><CardTitle>New Camera</CardTitle></CardHeader><CardContent>
          <CameraForm onSubmit={async (d) => { await createCamera.mutateAsync(d); setShowForm(false) }} onCancel={() => setShowForm(false)} isSubmitting={createCamera.isPending} />
        </CardContent></Card>
      )}

      {editing && (
        <Card><CardHeader><CardTitle>Edit Camera</CardTitle></CardHeader><CardContent>
          <CameraForm initial={editing} onSubmit={async (d) => { await updateCamera.mutateAsync(d); setEditing(null) }} onCancel={() => setEditing(null)} isSubmitting={updateCamera.isPending} />
        </CardContent></Card>
      )}

      <Card><CardContent className="p-0">
        {cameras && cameras.length > 0 ? (
          <table className="w-full text-sm">
            <thead><tr className="border-b border-border text-left text-muted-foreground">
              <th className="p-4">Name</th><th className="p-4">Location</th><th className="p-4">RTSP URL</th><th className="p-4">Status</th><th className="p-4 text-right">Actions</th>
            </tr></thead>
            <tbody>
              {cameras.map((c) => (
                <Fragment key={c.id}>
                  <tr className="border-b border-border last:border-0">
                    <td className="p-4 font-medium">{c.name}</td>
                    <td className="p-4">{c.location}</td>
                    <td className="p-4 font-mono text-xs">
                      {c.video_filename ? (
                        <span className="rounded bg-primary/10 px-2 py-0.5 text-xs text-primary font-sans font-medium">
                          Recorded Video: {c.video_filename}
                        </span>
                      ) : (
                        c.rtsp_url
                      )}
                    </td>
                    <td className="p-4"><span className={`rounded-full px-2 py-1 text-xs ${c.status === 'online' ? 'bg-green-500/20 text-green-400' : 'bg-red-500/20 text-red-400'}`}>{c.status}</span></td>
                    <td className="p-4"><div className="flex justify-end gap-2">
                      <Button variant="ghost" size="sm" onClick={() => setPreviewId(previewId === c.id ? null : c.id)} title={previewId === c.id ? 'Hide live view' : 'Show live view'}>
                        {previewId === c.id ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                      </Button>
                      <Button variant="ghost" size="sm" onClick={() => { setShowForm(false); setEditing(c) }}><Pencil className="h-4 w-4" /></Button>
                      <Button variant="ghost" size="sm" onClick={() => confirm(`Delete ${c.name}?`) && deleteCamera.mutate(c.id)}><Trash2 className="h-4 w-4 text-destructive" /></Button>
                    </div></td>
                  </tr>
                  {previewId === c.id && (
                    <tr key={`${c.id}-preview`} className="border-b border-border bg-muted/10">
                      <td colSpan={5} className="p-4">
                        <p className="mb-2 text-sm font-medium">Live view — {c.name}</p>
                        <CameraSnapshot cameraId={c.id} live className="max-h-96 w-full rounded-md border border-border object-contain" />
                      </td>
                    </tr>
                  )}
                </Fragment>
              ))}
            </tbody>
          </table>
        ) : <p className="p-8 text-center text-muted-foreground">No cameras yet.</p>}
      </CardContent></Card>
    </div>
  )
}
