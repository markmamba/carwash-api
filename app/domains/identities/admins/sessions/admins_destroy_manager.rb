# typed: true

module Identities
  module Admins
    module Sessions
      class AdminsDestroyManager

        extend T::Sig

        ADMIN_JWT_NAMESPACE = 'admin'

        sig do
          params(
            identities_admin: ::Identities::Admin,
            jwt_payload:      T::Hash[String, T.untyped]
          ).void
        end
        def self.execute(identities_admin:, jwt_payload:)
          jwt_admin_id = jwt_payload['admin_id']

          unless jwt_admin_id.present? && jwt_admin_id == identities_admin.id
            raise Errors::UnauthorizedError.new(
              title:    'Could not log you out',
              messages: {
                session: [ 'Your session is no longer valid.' ]
              },
              code:     'invalid_session'
            )
          end

          session = JWTSessions::Session.new(
            payload:                   jwt_payload,
            namespace:                 ADMIN_JWT_NAMESPACE,
            refresh_by_access_allowed: true
          )
          session.flush_by_access_payload
        end

      end
    end
  end
end
