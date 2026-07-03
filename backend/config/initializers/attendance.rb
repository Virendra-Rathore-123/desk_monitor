module Attendance
  mattr_accessor :away_threshold_minutes, default: ENV.fetch("AWAY_THRESHOLD_MINUTES", 5).to_i
end
