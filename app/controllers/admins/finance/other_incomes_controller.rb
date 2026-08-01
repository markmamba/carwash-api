# typed: true

module Admins
  module Finance
    class OtherIncomesController < ::Admins::AuthenticatedController

      def create
        request      = ::Finance::OtherIncomes::AdminsCreateRequest.new(params: params)
        other_income = ::Finance::OtherIncomes::AdminsCreateManager.execute(
          request:          request,
          identities_admin: CurrentRequest.identities_admin
        )

        render(
          json:   ::Finance::AdminsOtherIncomeBaseSerializer.new.serialize_to_json(other_income),
          status: :created,
        )
      end
    end
  end
end
