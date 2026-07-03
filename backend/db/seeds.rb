Admin.find_or_create_by!(email: "admin@deskmonitor.com") do |admin|
  admin.password = "password123"
  admin.password_confirmation = "password123"
end

puts "Seeded admin: admin@deskmonitor.com / password123"
