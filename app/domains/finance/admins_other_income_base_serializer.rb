module Finance
  class AdminsOtherIncomeBaseSerializer < Panko::Serializer

    attributes(
      :id,
      :uuid,
      :income_date,
      :source,
      :amount,
      :description,
      :status,
      :admin_created_by_id,
      :created_at,
      :updated_at,
    )

  end
end
