namespace :attendance do
  desc "Check for employees away longer than threshold and create notifications"
  task check_away: :environment do
    Attendance::CheckAwayJob.perform_now
  end
end
