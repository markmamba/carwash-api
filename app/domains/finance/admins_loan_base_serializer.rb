module Finance
  class AdminsLoanBaseSerializer < Panko::Serializer

    attributes(
      :id,
      :uuid,
      :borrower_name,
      :amount,
      :lent_on,
      :repaid_on,
      :notes,
      :status,
      :admin_created_by_id,
      :created_at,
      :updated_at,
    )

  end
end
