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

      def index
        request = ::Finance::Loans::AdminsIndexRequest.new(params: params)
        loans   = ::Finance::Loans::AdminsIndexManager.execute(request: request)

        paginate_and_render(
          request:     request,
          collection:  loans,
          serializer:  ::Finance::AdminsLoanBaseSerializer,
          object_name: 'loans'
        )
      end

      def show
        request = ::Finance::Loans::AdminsShowRequest.new(params: params)
        loan    = ::Finance::Loans::AdminsShowManager.execute(request: request)

        render(
          json:   ::Finance::AdminsLoanDetailSerializer.new.serialize_to_json(loan),
          status: :ok,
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

      def destroy
        request = ::Finance::Loans::AdminsDestroyRequest.new(params: params)

        ::Finance::Loans::AdminsDestroyManager.execute(request: request)

        render(
          json:   { message: 'Loan deleted successfully' },
          status: :ok
        )
      end

      def repay
        request = ::Finance::Loans::AdminsRepayRequest.new(params: params)
        loan    = ::Finance::Loans::AdminsRepayManager.execute(request: request)

        render(
          json:   ::Finance::AdminsLoanBaseSerializer.new.serialize_to_json(loan),
          status: :ok,
        )
      end

    end
  end
end
