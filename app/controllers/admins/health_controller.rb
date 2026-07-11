module Admins
  class HealthController < Admins::AuthenticatedController

    def show
      render json: { admin_id: CurrentRequest.identities_admin&.id }
    end

  end
end
