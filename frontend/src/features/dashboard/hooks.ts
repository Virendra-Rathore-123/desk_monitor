import { useEffect } from 'react'
import { useQuery, useQueryClient } from '@tanstack/react-query'
import { createConsumer } from '@rails/actioncable'
import { dashboardApi } from './api'

const cableUrl = `${window.location.protocol === 'https:' ? 'wss' : 'ws'}://${window.location.host}/cable`

export function useDashboard() {
  const queryClient = useQueryClient()

  const query = useQuery({
    queryKey: ['dashboard'],
    queryFn: dashboardApi.get,
    refetchInterval: 30000,
  })

  useEffect(() => {
    const consumer = createConsumer(cableUrl)
    const subscription = consumer.subscriptions.create('DashboardChannel', {
      received: () => {
        queryClient.invalidateQueries({ queryKey: ['dashboard'] })
      },
    })

    return () => {
      subscription.unsubscribe()
      consumer.disconnect()
    }
  }, [queryClient])

  return query
}
