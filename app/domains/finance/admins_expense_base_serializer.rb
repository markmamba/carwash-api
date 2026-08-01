module Finance
  class AdminsExpenseBaseSerializer < Panko::Serializer

    attributes(
      :id,
      :uuid,
      :expense_date,
      :category,
      :amount,
      :description,
      :status,
      :admin_created_by_id,
      :created_at,
      :updated_at,
    )

  end
end
