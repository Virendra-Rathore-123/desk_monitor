import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'

export function DashboardPage() {
  return (
    <div className="space-y-6">
      <h2 className="text-2xl font-semibold">Dashboard</h2>
      <Card>
        <CardHeader>
          <CardTitle>Overview</CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-muted-foreground">
            Welcome to the AI Office Seat Monitoring System. Use the navigation to manage
            employees, cameras, and desks. Real-time stats and notifications will appear here
            as features are added.
          </p>
        </CardContent>
      </Card>
    </div>
  )
}
