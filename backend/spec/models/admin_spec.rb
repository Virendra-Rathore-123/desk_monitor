require "rails_helper"

RSpec.describe Admin, type: :model do
  describe "authentication" do
    it "authenticates with valid password" do
      admin = create(:admin, password: "password123")
      expect(admin.valid_password?("password123")).to be true
      expect(admin.valid_password?("wrong")).to be false
    end
  end
end
