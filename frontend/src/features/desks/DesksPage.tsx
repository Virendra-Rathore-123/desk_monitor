import { useState } from 'react'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { z } from 'zod'
import { LayoutGrid, Plus, Trash2 } from 'lucide-react'
import { useQuery } from '@tanstack/react-query'
import { useAssignDesk, useCreateDesk, useDeleteDesk, useDeskAssignments, useDesks } from './hooks'
import { PolygonDrawer } from './PolygonDrawer'
import { camerasApi } from '@/features/cameras/api'
import { employeesApi } from '@/features/employees/api'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import type { PolygonPoint } from './PolygonDrawer'

const schema = z.object({
  desk_name: z.string().min(1),
  camera_id: z.number().min(1, 'Select a camera'),
  status: z.enum(['active', 'inactive']),
})

type FormData = z.infer<typeof schema>

export function DesksPage() {
  const { data: desks, isLoading } = useDesks()
  const { data: assignments } = useDeskAssignments()
  const { data: cameras } = useQuery({ queryKey: ['cameras'], queryFn: camerasApi.list })
  const { data: employees } = useQuery({ queryKey: ['employees'], queryFn: employeesApi.list })
  const createDesk = useCreateDesk()
  const deleteDesk = useDeleteDesk()
  const assignDesk = useAssignDesk()
  const [showForm, setShowForm] = useState(false)
  const [assignEmployee, setAssignEmployee] = useState<number>(0)
  const [assignDeskId, setAssignDeskId] = useState<number>(0)
  const [polygon, setPolygon] = useState<PolygonPoint[]>([])

  const { register, handleSubmit, watch, setValue, formState: { errors } } = useForm<FormData>({
    resolver: zodResolver(schema),
    defaultValues: { desk_name: '', camera_id: 0, status: 'active' },
  })

  const selectedCameraId = watch('camera_id')

  if (isLoading) return <div className="flex justify-center py-12"><div className="h-8 w-8 animate-spin rounded-full border-4 border-primary border-t-transparent" /></div>

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-2"><LayoutGrid className="h-6 w-6" /><h2 className="text-2xl font-semibold">Desks</h2></div>
        <Button onClick={() => { setPolygon([]); setShowForm(!showForm) }}><Plus className="mr-2 h-4 w-4" />Add Desk</Button>
      </div>

      {showForm && (
        <Card><CardHeader><CardTitle>New Desk</CardTitle></CardHeader><CardContent>
          <form onSubmit={handleSubmit(async (d: FormData) => {
            if (polygon.length < 3) return
            await createDesk.mutateAsync({
              desk_name: d.desk_name,
              camera_id: d.camera_id,
              status: d.status,
              polygon_coordinates: polygon,
            })
            setShowForm(false)
            setPolygon([])
          })} className="space-y-4">
            <div className="space-y-2">
              <label className="text-sm font-medium">Desk name</label>
              <Input placeholder="Desk name" {...register('desk_name')} />
              {errors.desk_name && <p className="text-sm text-destructive">{errors.desk_name.message}</p>}
            </div>
            <div className="space-y-2">
              <label className="text-sm font-medium">Camera</label>
              <select
                value={selectedCameraId || 0}
                onChange={(e) => {
                  setPolygon([])
                  setValue('camera_id', Number(e.target.value), { shouldValidate: true })
                }}
                className="flex h-10 w-full rounded-md border border-border bg-card px-3 text-sm"
              >
                <option value={0}>Select camera</option>
                {cameras?.map((c) => <option key={c.id} value={c.id}>{c.name}</option>)}
              </select>
              {errors.camera_id && <p className="text-sm text-destructive">{errors.camera_id.message}</p>}
            </div>
            <div className="space-y-2">
              <label className="text-sm font-medium">Desk area (click corners on camera image)</label>
              <PolygonDrawer cameraId={selectedCameraId} value={polygon} onChange={setPolygon} />
            </div>
            <div className="space-y-2">
              <label className="text-sm font-medium">Status</label>
              <select {...register('status')} className="flex h-10 w-full rounded-md border border-border bg-card px-3 text-sm">
                <option value="active">Active</option>
                <option value="inactive">Inactive</option>
              </select>
            </div>
            <Button type="submit" disabled={createDesk.isPending || polygon.length < 3}>
              {createDesk.isPending ? 'Creating...' : 'Create desk'}
            </Button>
          </form>
        </CardContent></Card>
      )}

      <Card><CardHeader><CardTitle>Desk Assignments</CardTitle></CardHeader><CardContent className="space-y-4">
        <div className="flex flex-wrap gap-2">
          <select value={assignEmployee} onChange={(e) => setAssignEmployee(Number(e.target.value))} className="h-10 rounded-md border border-border bg-card px-3 text-sm">
            <option value={0}>Select employee</option>
            {employees?.map((e) => <option key={e.id} value={e.id}>{e.name}</option>)}
          </select>
          <select value={assignDeskId} onChange={(e) => setAssignDeskId(Number(e.target.value))} className="h-10 rounded-md border border-border bg-card px-3 text-sm">
            <option value={0}>Select desk</option>
            {desks?.map((d) => <option key={d.id} value={d.id}>{d.desk_name}</option>)}
          </select>
          <Button onClick={() => assignDesk.mutate({ employeeId: assignEmployee, deskId: assignDeskId })} disabled={!assignEmployee || !assignDeskId}>Assign</Button>
        </div>
        {assignments && assignments.length > 0 ? (
          <ul className="space-y-2">{assignments.map((a) => <li key={a.id} className="text-sm">{a.employee_name} → {a.desk_name}</li>)}</ul>
        ) : <p className="text-sm text-muted-foreground">No active assignments.</p>}
      </CardContent></Card>

      <Card><CardContent className="p-0">
        {desks && desks.length > 0 ? (
          <table className="w-full text-sm">
            <thead><tr className="border-b border-border text-left text-muted-foreground">
              <th className="p-4">Name</th><th className="p-4">Camera</th><th className="p-4">Points</th><th className="p-4">Status</th><th className="p-4 text-right">Actions</th>
            </tr></thead>
            <tbody>{desks.map((d) => (
              <tr key={d.id} className="border-b border-border last:border-0">
                <td className="p-4 font-medium">{d.desk_name}</td>
                <td className="p-4">{d.camera_name}</td>
                <td className="p-4">{d.polygon_coordinates.length} corners</td>
                <td className="p-4">{d.status}</td>
                <td className="p-4 text-right"><Button variant="ghost" size="sm" onClick={() => confirm(`Delete ${d.desk_name}?`) && deleteDesk.mutate(d.id)}><Trash2 className="h-4 w-4 text-destructive" /></Button></td>
              </tr>
            ))}</tbody>
          </table>
        ) : <p className="p-8 text-center text-muted-foreground">No desks yet.</p>}
      </CardContent></Card>
    </div>
  )
}
