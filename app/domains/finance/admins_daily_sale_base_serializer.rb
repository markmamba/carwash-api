module Finance
  class AdminsDailySaleBaseSerializer < Panko::Serializer

    attributes(
      :id,
      :uuid,
      :sale_date,
      :plate_number,
      :car_type,
      :total_amount,
      :business_share,
      :staff_share,
      :staff_name,
      :notes,
      :status,
      :admin_created_by_id,
      :created_at,
      :updated_at,
    )

  end
end
