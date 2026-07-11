# typed: true

class CurrentRequest < ActiveSupport::CurrentAttributes

  extend T::Sig

  attribute(:identities_admin)

  # sig { returns(T::Boolean) }
  # def admin_authenticated?
  #   identities_admin.present?
  # end

  # sig { returns(T.nilable(Identities::Admin)).checked(:never) }
  # def identities_admin
  #   super
  # end

end
