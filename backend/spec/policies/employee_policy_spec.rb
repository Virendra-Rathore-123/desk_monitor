require "rails_helper"

RSpec.describe EmployeePolicy, type: :policy do
  subject(:policy) { described_class.new(user, employee) }

  let(:employee) { build(:employee) }

  context "when user is an admin" do
    let(:user) { create(:admin) }

    it { expect(policy.index?).to be true }
    it { expect(policy.show?).to be true }
    it { expect(policy.create?).to be true }
    it { expect(policy.update?).to be true }
    it { expect(policy.destroy?).to be true }
  end

  context "when user is not an admin" do
    let(:user) { nil }

    it { expect(policy.index?).to be false }
    it { expect(policy.show?).to be false }
    it { expect(policy.create?).to be false }
    it { expect(policy.update?).to be false }
    it { expect(policy.destroy?).to be false }
  end
end
