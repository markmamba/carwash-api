# typed: true

module Finance
  module Expenses
    class AdminsIndexRequest < BaseIndexRequest

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :expense_date

      sig { returns(T.nilable(String)) }
      attr_reader :category

      private

        sig { returns(T::Array[Symbol]) }
        def custom_permitted_params()
          [
            :expense_date,
            :category
          ]
        end

        def custom_params
          @expense_date = @permitted_params[:expense_date]
          @category     = @permitted_params[:category]
        end

    end
  end
end
