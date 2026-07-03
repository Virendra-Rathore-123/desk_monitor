import { useDashboard } from './hooks'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Users, UserCheck, UserX, Camera, Bell } from 'lucide-react'

function StatCard({ title, value, icon: Icon, color }: { title: string; value: number; icon: typeof Users; color: string }) {
  return (
    <Card>
      <CardContent className="flex items-center gap-4 p-6">
        <div className={`rounded-lg p-3 ${color}`}>
          <Icon className="h-6 w-6" />
        </div>
        <div>
          <p className="text-sm text-muted-foreground">{title}</p>
          <p className="text-3xl font-bold">{value}</p>
        </div>
      </CardContent>
    </Card>
  )
}

export function DashboardPage() {
  const { data, isLoading, error } = useDashboard()

  if (isLoading) {
    return <div className="flex justify-center py-12"><div className="h-8 w-8 animate-spin rounded-full border-4 border-primary border-t-transparent" /></div>
  }

  if (error || !data) {
    return <Card><CardContent className="py-8 text-center text-destructive">Failed to load dashboard.</CardContent></Card>
  }

  return (
    <div className="space-y-6">
      <h2 className="text-2xl font-semibold">Dashboard</h2>

      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        <StatCard title="Total Employees" value={data.total_employees} icon={Users} color="bg-blue-500/20 text-blue-400" />
        <StatCard title="Present" value={data.present_employees} icon={UserCheck} color="bg-green-500/20 text-green-400" />
        <StatCard title="Away" value={data.away_employees} icon={UserX} color="bg-orange-500/20 text-orange-400" />
        <StatCard title="Cameras" value={data.cameras} icon={Camera} color="bg-purple-500/20 text-purple-400" />
      </div>

      <Card>
        <CardHeader className="flex flex-row items-center gap-2">
          <Bell className="h-5 w-5" />
          <CardTitle>Recent Notifications</CardTitle>
        </CardHeader>
        <CardContent>
          {data.recent_notifications.length > 0 ? (
            <ul className="space-y-3">
              {data.recent_notifications.map((n) => (
                <li key={n.id} className="rounded-md border border-border p-3 text-sm">
                  <p>{n.message}</p>
                  <p className="mt-1 text-xs text-muted-foreground">{new Date(n.created_at).toLocaleString()}</p>
                </li>
              ))}
            </ul>
          ) : (
            <p className="text-muted-foreground">No notifications yet.</p>
          )}
        </CardContent>
      </Card>
    </div>
  )
}
