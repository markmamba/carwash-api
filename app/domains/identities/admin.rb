module Identities
  class Admin < ApplicationRecord

    self.table_name = 'identities_admins'

    has_secure_password

    enum :status, {
      active:   'active',
      archived: 'archived'
    }, prefix: :status

  end
end
