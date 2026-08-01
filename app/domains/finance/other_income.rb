module Finance
  class OtherIncome < ApplicationRecord

    self.table_name = 'finance_other_incomes'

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
