module Finance
  class DailyClosing < ApplicationRecord

    self.table_name = 'finance_daily_closings'

    belongs_to(
      :admin_created_by,
      class_name:  'Identities::Admin',
      foreign_key: :admin_created_by_id,
      optional:    true
    )

  end
end
