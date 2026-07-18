module Finance
  class AdminsDailyClosingDetailSerializer < AdminsDailyClosingBaseSerializer

    has_one(
      :admin_created_by,
      serializer: Identities::AdminsAdminBaseSerializer
    )

  end
end
