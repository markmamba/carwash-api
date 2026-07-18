module Finance
  class AdminsDailySaleDetailSerializer < AdminsDailySaleBaseSerializer

    has_one(
      :admin_created_by,
      serializer: Identities::AdminsAdminBaseSerializer
    )

  end
end
