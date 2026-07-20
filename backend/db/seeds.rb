admin = Admin.find_or_initialize_by(email: "admin@deskmonitor.com")
if admin.new_record?
  admin.password = "password123"
  admin.password_confirmation = "password123"
  admin.save!
  puts "Created default admin: admin@deskmonitor.com / password123"
else
  puts "Admin admin@deskmonitor.com already exists, skipping creation."
end
