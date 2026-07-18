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
    )

  end
end
