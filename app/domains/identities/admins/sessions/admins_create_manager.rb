# typed: true

module Identities
  module Admins
    module Sessions
      class AdminsCreateManager

        extend T::Sig

        ADMIN_JWT_NAMESPACE = 'admin'

        sig do
          params(
            request: AdminsCreateRequest
          ).returns(T::Hash[Symbol, T.untyped])
        end
        def self.execute(request:)
          validator = AdminsCreateValidator.new(request: request)

          unless validator.valid?
            raise Errors::ValidationError.new(
              title:    'There was an error when logging in',
              messages: validator.errors.messages,
              request:  { email: request.email }
            )
          end

          identities_admin = ::Identities::Admin.find_by(email: request.email)
          is_valid_login   = identities_admin.present? &&
                           identities_admin.status_active? &&
                           identities_admin.authenticate(request.password)

          unless is_valid_login
            raise Errors::UnauthorizedError.new(
              title:    'Could not log you in',
              messages: {
                base: [ 'Email or password is incorrect.' ]
              },
              code:     'invalid_credentials'
            )
          end

          session = JWTSessions::Session.new(
            payload:                   { admin_id: identities_admin.id },
            namespace:                 ADMIN_JWT_NAMESPACE,
            refresh_by_access_allowed: true
          )
          tokens  = session.login

          return {
            identities_admin: identities_admin,
            tokens:           tokens
          }
        end

      end
    end
  end
end
