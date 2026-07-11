module Admins
  class HealthController < Admins::AuthenticatedController

    # GET /admins/health
    #
    # Returns the health of the admin API.
    #
    # @return [Hash] The health of the admin API.
    # @example
    #   GET /admins/health
    #   { "admin_id": 1 }
    def show
      render json: { admin_id: CurrentRequest.identities_admin&.id }
    end

  end
end
