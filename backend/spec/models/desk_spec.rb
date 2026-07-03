require "rails_helper"

RSpec.describe Desk, type: :model do
  it "is valid with required attributes" do
    expect(build(:desk)).to be_valid
  end

  it "requires desk_name" do
    desk = build(:desk, desk_name: nil)
    expect(desk).not_to be_valid
  end

  it "requires polygon_coordinates" do
    desk = build(:desk, polygon_coordinates: nil)
    expect(desk).not_to be_valid
  end

  it "belongs to a camera" do
    desk = create(:desk)
    expect(desk.camera).to be_present
  end
end
