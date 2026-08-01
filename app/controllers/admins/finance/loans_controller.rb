# typed: true

module Admins
  module Finance
    class LoansController < ::Admins::AuthenticatedController

      def create
        request = ::Finance::Loans::AdminsCreateRequest.new(params: params)
        loan    = ::Finance::Loans::AdminsCreateManager.execute(
          request:          request,
          identities_admin: CurrentRequest.identities_admin
        )

        render(
          json:   ::Finance::AdminsLoanBaseSerializer.new.serialize_to_json(loan),
          status: :created,
        )
      end

      def update
        request = ::Finance::Loans::AdminsUpdateRequest.new(params: params)
        loan    = ::Finance::Loans::AdminsUpdateManager.execute(request: request)

        render(
          json:   ::Finance::AdminsLoanBaseSerializer.new.serialize_to_json(loan),
          status: :ok,
        )
      end

    end
  end
end
