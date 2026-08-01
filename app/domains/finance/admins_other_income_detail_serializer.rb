module Finance
  class AdminsOtherIncomeDetailSerializer < AdminsOtherIncomeBaseSerializer

    has_one(
      :admin_created_by,
      serializer: Identities::AdminsAdminBaseSerializer
    )

  end
end
