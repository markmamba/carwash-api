module Finance
  class AdminsBankDepositBaseSerializer < Panko::Serializer

    attributes(
      :id,
      :uuid,
      :deposit_date,
      :amount,
      :reference,
      :notes,
      :status,
      :admin_created_by_id,
    )

  end
end
