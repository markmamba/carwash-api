module Finance
  class AdminsExpenseDetailSerializer < AdminsExpenseBaseSerializer

    has_one(
      :admin_created_by,
      serializer: Identities::AdminsAdminBaseSerializer
    )

  end
end
