# typed: true

module Admins
  module Identities
    module Admins
      class SessionsController < ::Admins::AuthenticatedController

        extend T::Sig

        skip_before_action :authenticate, only: [ :create, :current ]

        before_action :authenticate_for_current, only: [ :current ]

        # POST /admins/identities/admins/sessions
        def create
          request = ::Identities::Admins::Sessions::AdminsCreateRequest.new(params: params)
          result  = ::Identities::Admins::Sessions::AdminsCreateManager.execute(request: request)

          set_session_cookies(
            token:              result[:tokens],
            access_cookie_name: ::Admins::AuthenticatedController::ADMIN_ACCESS_COOKIE,
            csrf_cookie_name:   ::Admins::AuthenticatedController::ADMIN_CSRF_COOKIE
          )

          render(
            json:   ::Identities::AdminsAdminBaseSerializer.new.serialize_to_json(result[:identities_admin]),
            status: :ok,
          )
        end

        # DELETE /admins/identities/admins/sessions
        def destroy
          ::Identities::Admins::Sessions::AdminsDestroyManager.execute(
            identities_admin: CurrentRequest.identities_admin,
            jwt_payload:      payload
          )

          remove_session_cookies(
            access_cookie_name: ::Admins::AuthenticatedController::ADMIN_ACCESS_COOKIE,
            csrf_cookie_name:   ::Admins::AuthenticatedController::ADMIN_CSRF_COOKIE
          )

          render(
            json:   { message: 'Logged out successfully' },
            status: :ok
          )
        end

        # GET /admins/identities/admins/sessions/current
        def current
          result = ::Identities::Admins::Sessions::AdminsCurrentManager.execute(
            identities_admin: CurrentRequest.identities_admin,
            jwt_payload:      claimless_payload
          )

          set_session_cookies(
            token:              result[:tokens],
            access_cookie_name: ::Admins::AuthenticatedController::ADMIN_ACCESS_COOKIE,
            csrf_cookie_name:   ::Admins::AuthenticatedController::ADMIN_CSRF_COOKIE
          )

          render(
            json:   ::Identities::AdminsAdminBaseSerializer.new.serialize_to_json(result[:identities_admin]),
            status: :ok,
          )
        end

        private

          # Allows refresh when the access token is expired (refresh-by-access flow).
          sig { void }
          def authenticate_for_current
            authorize_refresh_by_access_cookie!()

            identities_admin_id = claimless_payload['admin_id']
            raise JWTSessions::Errors::InvalidPayload unless identities_admin_id.present?

            current_identities_admin = ::Identities::Admin.find_by(id: identities_admin_id)

            if current_identities_admin.nil? || current_identities_admin.status_archived?
              remove_session_cookies(
                access_cookie_name: ::Admins::AuthenticatedController::ADMIN_ACCESS_COOKIE,
                csrf_cookie_name:   ::Admins::AuthenticatedController::ADMIN_CSRF_COOKIE
              )
              raise JWTSessions::Errors::Unauthorized.new()
            end

            CurrentRequest.identities_admin = current_identities_admin
          end

      end
    end
  end
end
