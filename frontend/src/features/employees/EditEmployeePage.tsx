import { useNavigate, useParams } from 'react-router-dom'
import { useEmployee, useUpdateEmployee } from './hooks'
import { EmployeeForm } from './EmployeeForm'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Button } from '@/components/ui/button'

export function EditEmployeePage() {
  const { id } = useParams<{ id: string }>()
  const navigate = useNavigate()
  const employeeId = Number(id)
  const { data: employee, isLoading, error } = useEmployee(employeeId)
  const updateEmployee = useUpdateEmployee(employeeId)

  if (isLoading) {
    return (
      <div className="flex justify-center py-12">
        <div className="h-8 w-8 animate-spin rounded-full border-4 border-primary border-t-transparent" />
      </div>
    )
  }

  if (error || !employee) {
    return (
      <Card>
        <CardContent className="py-8 text-center">
          <p className="text-destructive mb-4">Employee not found.</p>
          <Button variant="outline" onClick={() => navigate('/employees')}>
            Back to Employees
          </Button>
        </CardContent>
      </Card>
    )
  }

  return (
    <Card className="max-w-lg">
      <CardHeader>
        <CardTitle>Edit Employee</CardTitle>
      </CardHeader>
      <CardContent>
        <EmployeeForm
          employee={employee}
          onSubmit={async (data) => {
            await updateEmployee.mutateAsync(data)
            navigate('/employees')
          }}
          onCancel={() => navigate('/employees')}
          isSubmitting={updateEmployee.isPending}
        />
      </CardContent>
    </Card>
  )
}
