# typed: true
# frozen_string_literal: true

# Shared cookie I/O for admin JWT sessions.
# Note: To be included in a controller
#
# Admin cookie names (used by Admins::AuthenticatedController):
# - admin_jwt_access / ADMIN_CSRF_TOKEN
module SessionCookieManager

  extend ActiveSupport::Concern
  extend T::Helpers

  # To tell sorbet `cookies` and `request` functions exist
  requires_ancestor { ActionController::Cookies }
  requires_ancestor { ActionController::Metal }

  private

    # Sets both the access cookie (http_only: true) and CSRF cookie (http_only: false).
    def set_session_cookies(token:, access_cookie_name:, csrf_cookie_name:)
      cookie_expires = Time.current + JWTSessions.refresh_exp_time.second

      is_prod_security = Rails.env.production? || Rails.env.staging?

      cookies[access_cookie_name] = {
        value:     token[:access],
        http_only: true,
        expires:   cookie_expires,
        secure:    is_prod_security,
        domain:    cookie_domain(),
        path:      '/',
        same_site: is_prod_security ? :none : :lax
      }

      cookies[csrf_cookie_name] = {
        value:     token[:csrf],
        http_only: false,
        expires:   cookie_expires,
        secure:    is_prod_security,
        domain:    cookie_domain(),
        path:      '/',
        same_site: is_prod_security ? :none : :lax
      }
    end

    # Deletes both the access and CSRF cookies.
    def remove_session_cookies(access_cookie_name:, csrf_cookie_name:)
      cookies.delete(access_cookie_name, { value: '', domain: cookie_domain() })
      cookies.delete(csrf_cookie_name,   { value: '', domain: cookie_domain() })
    end

    def cookie_domain
      return :all if Rails.env.development?

      host = request.host.to_s

      if host.end_with?('scorpio-carwash.com')
        '.scorpio-carwash.com'
      else
        :all
      end
    end

end
