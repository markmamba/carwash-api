module Finance
  class Loan < ApplicationRecord

    self.table_name = 'finance_loans'

    belongs_to(
      :admin_created_by,
      class_name:  'Identities::Admin',
      foreign_key: :admin_created_by_id,
      optional:    true
    )

    enum :status, {
      active:   'active',
      repaid:   'repaid',
      archived: 'archived'
    }, prefix: :status

  end
end
