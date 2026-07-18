module Finance
  module Expenses
    class AdminsCreateValidator

      include ActiveModel::Validations

      attr_reader(
        :expense_date,
        :category,
        :amount
      )

      validates_presence_of(
        :expense_date,
        :category,
        :amount,
        message: '%{attribute} is required'
      )

      validate :expense_date_valid?
      validate :amount_valid?

      def initialize(request:)
        @expense_date = request.expense_date
        @category     = request.category
        @amount       = request.amount
      end

      private

        def expense_date_valid?
          return if expense_date.blank?

          Date.parse(expense_date)
        rescue ArgumentError
          errors.add(:expense_date, 'Expense date must be a valid date (YYYY-MM-DD)')
        end

        def amount_valid?
          return if amount.blank?

          parsed_amount = BigDecimal(amount.to_s)

          if parsed_amount <= 0
            errors.add(:amount, 'Amount must be greater than zero')
          end
        rescue ArgumentError
          errors.add(:amount, 'Amount must be a valid number')
        end

    end
  end
end
