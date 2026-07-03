class DeskPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.includes(:camera).all
    end
  end
end
