# typed: true

module Finance
  module Expenses
    class AdminsDestroyManager

      extend T::Sig

      sig do
        params(
          request: AdminsDestroyRequest
        ).void
      end
      def self.execute(request:)
        expense = Finance::Expense.find_by!(
          id:     request.id,
          status: Finance::Expense.statuses[:active]
        )

        ActiveRecord::Base.transaction do
          expense.update!(status: Finance::Expense.statuses[:archived])
        end
      end

    end
  end
end
