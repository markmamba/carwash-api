module Finance
  class AdminsDailyClosingBaseSerializer < Panko::Serializer

    attributes(
      :id,
      :uuid,
      :closing_date,
      :lunch_deduction,
      :notes,
      :admin_created_by_id,
      :created_at,
      :updated_at,
    )

  end
end
