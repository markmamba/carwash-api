module Finance
  class AdminsLoanDetailSerializer < AdminsLoanBaseSerializer

    has_one(
      :admin_created_by,
      serializer: Identities::AdminsAdminBaseSerializer
    )

  end
end
