# typed: true

module Finance
  module Expenses
    class AdminsShowManager

      extend T::Sig

      sig do
        params(
          request: AdminsShowRequest
        ).returns(
          Finance::Expense
        )
      end
      def self.execute(request:)
        expense = Finance::Expense
          .includes(:admin_created_by)
          .find(request.id)

        return expense
      end

    end
  end
end
