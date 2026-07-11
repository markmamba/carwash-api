# typed: true

module Identities
  module Admins
    module Sessions
      class AdminsCreateRequest

        extend T::Sig

        sig { returns(T.nilable(String)) }
        attr_reader :email

        sig { returns(T.nilable(String)) }
        attr_reader :password

        sig { params(params: ActionController::Parameters).void }
        def initialize(params:)
          permitted_params = params.permit(
            :email,
            :password
          )

          @email    = permitted_params[:email]
          @password = permitted_params[:password]
        end

      end
    end
  end
end
