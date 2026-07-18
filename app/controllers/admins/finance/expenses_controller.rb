# typed: true

module Admins
  module Finance
    class ExpensesController < ::Admins::AuthenticatedController

      def create
        request = ::Finance::Expenses::AdminsCreateRequest.new(params: params)
        expense = ::Finance::Expenses::AdminsCreateManager.execute(
          request:          request,
          identities_admin: CurrentRequest.identities_admin
        )

        render(
          json:   ::Finance::AdminsExpenseBaseSerializer.new.serialize_to_json(expense),
          status: :created,
        )
      end

      def index
        request  = ::Finance::Expenses::AdminsIndexRequest.new(params: params)
        expenses = ::Finance::Expenses::AdminsIndexManager.execute(request: request)

        paginate_and_render(
          request:     request,
          collection:  expenses,
          serializer:  ::Finance::AdminsExpenseBaseSerializer,
          object_name: 'expenses'
        )
      end

      def show
        request = ::Finance::Expenses::AdminsShowRequest.new(params: params)
        expense = ::Finance::Expenses::AdminsShowManager.execute(request: request)

        render(
          json:   ::Finance::AdminsExpenseDetailSerializer.new.serialize_to_json(expense),
          status: :ok,
        )
      end

      def update
        request = ::Finance::Expenses::AdminsUpdateRequest.new(params: params)
        expense = ::Finance::Expenses::AdminsUpdateManager.execute(request: request)

        render(
          json:   ::Finance::AdminsExpenseBaseSerializer.new.serialize_to_json(expense),
          status: :ok,
        )
      end

      def destroy
        request = ::Finance::Expenses::AdminsDestroyRequest.new(params: params)

        ::Finance::Expenses::AdminsDestroyManager.execute(request: request)

        render(
          json:   { message: 'Expense deleted successfully' },
          status: :ok
        )
      end

    end
  end
end
