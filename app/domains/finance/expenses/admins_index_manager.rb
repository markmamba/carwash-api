# typed: true

module Finance
  module Expenses
    class AdminsIndexManager

      extend T::Sig

      sig do
        params(
          request: AdminsIndexRequest
        ).returns(ActiveRecord::Relation)
      end
      def self.execute(request:)
        validator = AdminsIndexValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when fetching expenses',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        expenses = Finance::Expense
          .where(status: Finance::Expense.statuses[:active])

        if request.expense_date.present?
          expenses = expenses.where(expense_date: request.expense_date)
        end

        if request.category.present?
          expenses = expenses.where(category: request.category)
        end

        if request.order_by.present?
          expenses = expenses.order(
            validator.order_by.to_sym => validator.order_dir.to_sym
          )
        end

        return expenses
      end

    end
  end
end
