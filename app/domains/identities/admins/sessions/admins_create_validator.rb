module Identities
  module Admins
    module Sessions
      class AdminsCreateValidator

        include ActiveModel::Validations

        attr_reader(
          :email,
          :password
        )

        validates_presence_of(
          :email,
          :password,
          message: '%{attribute} is required'
        )

        def initialize(request:)
          @email    = request.email
          @password = request.password
        end

      end
    end
  end
end
