# typed: true

module Admins
  module Finance
    class BankDepositsController < ::Admins::AuthenticatedController

      def create
        request      = ::Finance::BankDeposits::AdminsCreateRequest.new(params: params)
        bank_deposit = ::Finance::BankDeposits::AdminsCreateManager.execute(
          request:          request,
          identities_admin: CurrentRequest.identities_admin
        )

        render(
          json:   ::Finance::AdminsBankDepositBaseSerializer.new.serialize_to_json(bank_deposit),
          status: :created,
        )
      end

      def index
        request       = ::Finance::BankDeposits::AdminsIndexRequest.new(params: params)
        bank_deposits = ::Finance::BankDeposits::AdminsIndexManager.execute(request: request)

        paginate_and_render(
          request:     request,
          collection:  bank_deposits,
          serializer:  ::Finance::AdminsBankDepositBaseSerializer,
          object_name: 'bank_deposits'
        )
      end

      def show
        request      = ::Finance::BankDeposits::AdminsShowRequest.new(params: params)
        bank_deposit = ::Finance::BankDeposits::AdminsShowManager.execute(request: request)

        render(
          json:   ::Finance::AdminsBankDepositDetailSerializer.new.serialize_to_json(bank_deposit),
          status: :ok,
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

      def destroy
        request = ::Finance::BankDeposits::AdminsDestroyRequest.new(params: params)

        ::Finance::BankDeposits::AdminsDestroyManager.execute(request: request)

        render(
          json:   { message: 'Bank deposit deleted successfully' },
          status: :ok
        )
      end

    end
  end
end
