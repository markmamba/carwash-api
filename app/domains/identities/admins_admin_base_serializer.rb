module Identities
  class AdminsAdminBaseSerializer < Panko::Serializer

    attributes(
      :id,
      :uuid,
      :email,
      :status,
      :created_at,
      :updated_at,
    )

  end
end
