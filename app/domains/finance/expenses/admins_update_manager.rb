# typed: true

module Finance
  module Expenses
    class AdminsUpdateManager

      extend T::Sig

      sig do
        params(
          request: AdminsUpdateRequest
        ).returns(
          Finance::Expense
        )
      end
      def self.execute(request:)
        expense = Finance::Expense.find_by!(
          id:     request.id,
          status: Finance::Expense.statuses[:active]
        )

        validator = AdminsUpdateValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when updating the expense',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        expense.assign_attributes(
          expense_date: request.expense_date,
          category:     request.category,
          amount:       request.amount,
          description:  request.description
        )

        ActiveRecord::Base.transaction do
          expense.save!
        end

        return expense
      end

    end
  end
end
