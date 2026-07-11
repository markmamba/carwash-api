# typed: true

module Admins
  class AuthenticatedController < ApplicationController

    include ActionController::Cookies
    include JWTSessions::RailsAuthorization
    include SessionCookieManager

    extend T::Sig

    rescue_from(JWTSessions::Errors::Unauthorized, with: :not_authorized)

    before_action :authenticate

    ADMIN_ACCESS_COOKIE = 'admin_jwt_access'
    ADMIN_CSRF_COOKIE   = 'ADMIN_CSRF_TOKEN'
    ADMIN_NAMESPACE     = 'admin'

    private

      # Validates the admin's access token from admin cookies.
      # Sets CurrentRequest.identities_admin for downstream use.
      sig { void }
      def authenticate
        authorize_by_access_cookie!()

        identities_admin_id = payload['admin_id']
        raise JWTSessions::Errors::InvalidPayload unless identities_admin_id.present?

        current_identities_admin = ::Identities::Admin.find_by(id: identities_admin_id)

        if current_identities_admin.nil? || current_identities_admin.status_archived?
          remove_session_cookies(
            access_cookie_name: ADMIN_ACCESS_COOKIE,
            csrf_cookie_name:   ADMIN_CSRF_COOKIE
          )
          raise JWTSessions::Errors::Unauthorized.new()
        end

        CurrentRequest.identities_admin = current_identities_admin
      end

      # Override jwt_sessions' cookie reader to use admin-specific cookie names.
      # This is the single method the gem uses to read tokens from cookies.
      # By remapping here, authorize_by_access_cookie!, payload, and CSRF
      # checks all work correctly with admin cookie names.
      def token_from_cookies(token_type, required: true)
        cookie_name = case token_type.to_s
                        when 'access'  then ADMIN_ACCESS_COOKIE
                        when 'refresh' then ADMIN_ACCESS_COOKIE # not used — refresh_by_access links via access token
                        else request_cookies[JWTSessions.cookie_by(token_type)]
        end

        token = request_cookies[cookie_name]
        raise JWTSessions::Errors::Unauthorized, 'Token is not found' if !token && required

        token
      end

      def not_authorized(error)
        render(
          json:   {
            status_name: 'unauthorized',
            status:      401,
            code:        'admin_identity_required',
            title:       'You must be logged in to continue',
            messages:    {
              session: [ 'You must be logged in as an admin to access this page.' ]
            },
            server:      'api'
          },
          status: :unauthorized
        )
      end

  end
end
