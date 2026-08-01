# typed: true

module Admins
  module Finance
    class BankDepositsController < ::Admins::AuthenticatedController

      def create
        request = ::Finance::BankDeposits::AdminsCreateRequest.new(params: params)
        bank_deposit = ::Finance::BankDeposits::AdminsCreateManager.execute(
          request:          request,
          identities_admin: CurrentRequest.identities_admin
        )

        render(
          json:   ::Finance::AdminsBankDepositBaseSerializer.new.serialize_to_json(bank_deposit),
          status: :created,
        )
      end

    end
  end
end
