module Finance
  class DailySale < ApplicationRecord

    self.table_name = 'finance_daily_sales'

    belongs_to(
      :admin_created_by,
      class_name:  'Identities::Admin',
      foreign_key: :admin_created_by_id,
      optional:    true
    )

    enum :status, {
      active:   'active',
      archived: 'archived'
    }, prefix: :status

  end
end
