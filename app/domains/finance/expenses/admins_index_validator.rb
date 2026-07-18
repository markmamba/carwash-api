# typed: true

module Finance
  module Expenses
    class AdminsIndexValidator < BaseIndexValidator

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :expense_date

      validate :expense_date_valid?

      sig { params(request: AdminsIndexRequest).void }
      def initialize(request:)
        super(request: request)
        @expense_date = request.expense_date
      end

      private

        sig { returns(T::Array[String]) }
        def valid_order_columns
          [
            'id',
            'expense_date',
            'category',
            'amount',
            'created_at',
            'updated_at'
          ]
        end

        sig { void }
        def expense_date_valid?
          return if expense_date.blank?

          Date.parse(expense_date)
        rescue ArgumentError
          errors.add(:expense_date, 'Expense date must be a valid date (YYYY-MM-DD)')
        end

    end
  end
end
