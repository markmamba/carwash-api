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

      def update
        request      = ::Finance::BankDeposits::AdminsUpdateRequest.new(params: params)
        bank_deposit = ::Finance::BankDeposits::AdminsUpdateManager.execute(request: request)

        render(
          json:   ::Finance::AdminsBankDepositBaseSerializer.new.serialize_to_json(bank_deposit),
          status: :ok,
        )
      end
    end
  end
end
