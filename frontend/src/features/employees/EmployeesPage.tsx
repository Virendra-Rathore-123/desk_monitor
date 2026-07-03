import { useState } from 'react'
import { Link } from 'react-router-dom'
import { Pencil, Plus, Trash2, Users } from 'lucide-react'
import { useDeleteEmployee, useEmployees } from './hooks'
import { EmployeeForm } from './EmployeeForm'
import { useCreateEmployee } from './hooks'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import type { Employee } from './types'

export function EmployeesPage() {
  const { data: employees, isLoading, error } = useEmployees()
  const createEmployee = useCreateEmployee()
  const deleteEmployee = useDeleteEmployee()
  const [showForm, setShowForm] = useState(false)
  const [deletingId, setDeletingId] = useState<number | null>(null)

  const handleDelete = async (employee: Employee) => {
    if (!confirm(`Delete ${employee.name}?`)) return
    setDeletingId(employee.id)
    try {
      await deleteEmployee.mutateAsync(employee.id)
    } finally {
      setDeletingId(null)
    }
  }

  if (isLoading) {
    return (
      <div className="flex justify-center py-12">
        <div className="h-8 w-8 animate-spin rounded-full border-4 border-primary border-t-transparent" />
      </div>
    )
  }

  if (error) {
    return (
      <Card>
        <CardContent className="py-8 text-center text-destructive">
          Failed to load employees. Please try again.
        </CardContent>
      </Card>
    )
  }

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-2">
          <Users className="h-6 w-6" />
          <h2 className="text-2xl font-semibold">Employees</h2>
        </div>
        <Button onClick={() => setShowForm(true)}>
          <Plus className="mr-2 h-4 w-4" />
          Add Employee
        </Button>
      </div>

      {showForm && (
        <Card>
          <CardHeader>
            <CardTitle>New Employee</CardTitle>
          </CardHeader>
          <CardContent>
            <EmployeeForm
              onSubmit={async (data) => {
                await createEmployee.mutateAsync(data)
                setShowForm(false)
              }}
              onCancel={() => setShowForm(false)}
              isSubmitting={createEmployee.isPending}
            />
          </CardContent>
        </Card>
      )}

      <Card>
        <CardContent className="p-0">
          {employees && employees.length > 0 ? (
            <div className="overflow-x-auto">
              <table className="w-full text-sm">
                <thead>
                  <tr className="border-b border-border text-left text-muted-foreground">
                    <th className="p-4 font-medium">Photo</th>
                    <th className="p-4 font-medium">Name</th>
                    <th className="p-4 font-medium">Employee ID</th>
                    <th className="p-4 font-medium">Email</th>
                    <th className="p-4 font-medium">Department</th>
                    <th className="p-4 font-medium text-right">Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {employees.map((employee) => (
                    <tr key={employee.id} className="border-b border-border last:border-0">
                      <td className="p-4">
                        {employee.photo_url ? (
                          <img
                            src={employee.photo_url}
                            alt={employee.name}
                            className="h-10 w-10 rounded-full object-cover"
                          />
                        ) : (
                          <div className="flex h-10 w-10 items-center justify-center rounded-full bg-muted text-muted-foreground">
                            {employee.name.charAt(0)}
                          </div>
                        )}
                      </td>
                      <td className="p-4 font-medium">{employee.name}</td>
                      <td className="p-4">{employee.employee_id}</td>
                      <td className="p-4">{employee.email}</td>
                      <td className="p-4">{employee.department}</td>
                      <td className="p-4">
                        <div className="flex justify-end gap-2">
                          <Link to={`/employees/${employee.id}/edit`}>
                            <Button variant="ghost" size="sm">
                              <Pencil className="h-4 w-4" />
                            </Button>
                          </Link>
                          <Button
                            variant="ghost"
                            size="sm"
                            onClick={() => handleDelete(employee)}
                            disabled={deletingId === employee.id}
                          >
                            <Trash2 className="h-4 w-4 text-destructive" />
                          </Button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          ) : (
            <p className="p-8 text-center text-muted-foreground">No employees yet.</p>
          )}
        </CardContent>
      </Card>
    </div>
  )
}
