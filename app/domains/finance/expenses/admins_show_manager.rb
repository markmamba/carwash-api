# typed: true

module Finance
  module Expenses
    class AdminsShowManager

      extend T::Sig

      sig do
        params(
          request: Finance::Expenses::AdminsShowRequest
        ).returns(
          Finance::Expense
        )
      end
      def self.execute(request:)
        id      = request.id

        if id.nil?
          raise Errors::ValidationError.new(
            message: 'ExpenseID is required'
          )
        end

        expense = Finance::Expense
          .includes(:admin_created_by)
          .find(id)

        return expense
      end

    end
  end
end
