import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { z } from 'zod'
import { useState } from 'react'
import type { Employee } from './types'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'

const employeeSchema = z.object({
  name: z.string().min(1, 'Name is required'),
  employee_id: z.string().min(1, 'Employee ID is required'),
  email: z.string().email('Please enter a valid email'),
  department: z.string().min(1, 'Department is required'),
})

type EmployeeSchema = z.infer<typeof employeeSchema>

interface EmployeeFormProps {
  employee?: Employee
  onSubmit: (data: EmployeeSchema & { photo?: File | null }) => Promise<void>
  onCancel: () => void
  isSubmitting?: boolean
}

export function EmployeeForm({ employee, onSubmit, onCancel, isSubmitting }: EmployeeFormProps) {
  const [photo, setPhoto] = useState<File | null>(null)
  const [error, setError] = useState<string | null>(null)

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<EmployeeSchema>({
    resolver: zodResolver(employeeSchema),
    defaultValues: {
      name: employee?.name ?? '',
      employee_id: employee?.employee_id ?? '',
      email: employee?.email ?? '',
      department: employee?.department ?? '',
    },
  })

  const handleFormSubmit = async (data: EmployeeSchema) => {
    setError(null)
    try {
      await onSubmit({ ...data, photo })
    } catch {
      setError('Failed to save employee. Please check the form and try again.')
    }
  }

  return (
    <form onSubmit={handleSubmit(handleFormSubmit)} className="space-y-4">
      <div className="space-y-2">
        <label htmlFor="name" className="text-sm font-medium">Name</label>
        <Input id="name" {...register('name')} />
        {errors.name && <p className="text-sm text-destructive">{errors.name.message}</p>}
      </div>

      <div className="space-y-2">
        <label htmlFor="employee_id" className="text-sm font-medium">Employee ID</label>
        <Input id="employee_id" {...register('employee_id')} />
        {errors.employee_id && (
          <p className="text-sm text-destructive">{errors.employee_id.message}</p>
        )}
      </div>

      <div className="space-y-2">
        <label htmlFor="email" className="text-sm font-medium">Email</label>
        <Input id="email" type="email" {...register('email')} />
        {errors.email && <p className="text-sm text-destructive">{errors.email.message}</p>}
      </div>

      <div className="space-y-2">
        <label htmlFor="department" className="text-sm font-medium">Department</label>
        <Input id="department" {...register('department')} />
        {errors.department && (
          <p className="text-sm text-destructive">{errors.department.message}</p>
        )}
      </div>

      <div className="space-y-2">
        <label htmlFor="photo" className="text-sm font-medium">Photo</label>
        {employee?.photo_url && !photo && (
          <img
            src={employee.photo_url}
            alt={employee.name}
            className="h-16 w-16 rounded-full object-cover"
          />
        )}
        <Input
          id="photo"
          type="file"
          accept="image/*"
          onChange={(e) => setPhoto(e.target.files?.[0] ?? null)}
        />
      </div>

      {error && <p className="text-sm text-destructive">{error}</p>}

      <div className="flex gap-2 justify-end">
        <Button type="button" variant="outline" onClick={onCancel}>
          Cancel
        </Button>
        <Button type="submit" disabled={isSubmitting}>
          {isSubmitting ? 'Saving...' : employee ? 'Update' : 'Create'}
        </Button>
      </div>
    </form>
  )
}
