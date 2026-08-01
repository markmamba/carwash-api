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

      def index
        request       = ::Finance::OtherIncomes::AdminsIndexRequest.new(params: params)
        other_incomes = ::Finance::OtherIncomes::AdminsIndexManager.execute(request: request)

        paginate_and_render(
          request:     request,
          collection:  other_incomes,
          serializer:  ::Finance::AdminsOtherIncomeBaseSerializer,
          object_name: 'other_incomes'
        )
      end

      def show
        request      = ::Finance::OtherIncomes::AdminsShowRequest.new(params: params)
        other_income = ::Finance::OtherIncomes::AdminsShowManager.execute(request: request)

        render(
          json:   ::Finance::AdminsOtherIncomeDetailSerializer.new.serialize_to_json(other_income),
          status: :ok,
        )
      end

      def update
        request      = ::Finance::OtherIncomes::AdminsUpdateRequest.new(params: params)
        other_income = ::Finance::OtherIncomes::AdminsUpdateManager.execute(request: request)

        render(
          json:   ::Finance::AdminsOtherIncomeBaseSerializer.new.serialize_to_json(other_income),
          status: :ok,
        )
      end

      def destroy
        request = ::Finance::OtherIncomes::AdminsDestroyRequest.new(params: params)

        ::Finance::OtherIncomes::AdminsDestroyManager.execute(request: request)

        render(
          json:   { message: 'Other income deleted successfully' },
          status: :ok
        )
      end

    end
  end
end
