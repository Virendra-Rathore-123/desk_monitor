require "rails_helper"

RSpec.describe Camera, type: :model do
  describe "validations" do
    it "is valid with required attributes" do
      expect(build(:camera)).to be_valid
    end

    it "requires name" do
      camera = build(:camera, name: nil)
      expect(camera).not_to be_valid
      expect(camera.errors[:name]).to be_present
    end

    it "requires location" do
      camera = build(:camera, location: nil)
      expect(camera).not_to be_valid
      expect(camera.errors[:location]).to be_present
    end

    it "requires rtsp_url" do
      camera = build(:camera, rtsp_url: nil)
      expect(camera).not_to be_valid
      expect(camera.errors[:rtsp_url]).to be_present
    end

    it "requires a valid status" do
      expect { build(:camera, status: "invalid") }.to raise_error(ArgumentError)
    end
  end

  describe "status" do
    it "defaults to online" do
      camera = create(:camera)
      expect(camera.status).to eq("online")
    end
  end
end
