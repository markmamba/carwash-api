# typed: true

module Identities
  module Admins
    module Sessions
      class AdminsCurrentManager

        extend T::Sig

        ADMIN_JWT_NAMESPACE = 'admin'

        sig do
          params(
            identities_admin: ::Identities::Admin,
            jwt_payload:      T::Hash[String, T.untyped]
          ).returns(T::Hash[Symbol, T.untyped])
        end
        def self.execute(identities_admin:, jwt_payload:)
          jwt_admin_id = jwt_payload['admin_id']

          unless jwt_admin_id.present? && jwt_admin_id == identities_admin.id
            raise Errors::UnauthorizedError.new(
              title:    'Your session has expired',
              messages: {
                session: [ 'Please log in again to continue.' ]
              },
              code:     'invalid_session'
            )
          end

          session = JWTSessions::Session.new(
            payload:                   jwt_payload,
            namespace:                 ADMIN_JWT_NAMESPACE,
            refresh_by_access_allowed: true
          )
          tokens  = session.refresh_by_access_payload

          return {
            identities_admin: identities_admin,
            tokens:           tokens
          }
        end

      end
    end
  end
end
