module Finance
  class AdminsBankDepositDetailSerializer < AdminsBankDepositBaseSerializer

    has_one(
      :admin_created_by,
      serializer: Identities::AdminsAdminBaseSerializer
    )

  end
end
