class DashboardChannel < ApplicationCable::Channel
  def subscribed
    stream_from "dashboard"
  end

  def self.broadcast_update
    ActionCable.server.broadcast("dashboard", { event: "dashboard_updated", at: Time.current.iso8601 })
  end
end
