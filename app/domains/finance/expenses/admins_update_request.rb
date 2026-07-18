# typed: true

module Finance
  module Expenses
    class AdminsUpdateRequest

      extend T::Sig

      sig { returns(T.nilable(Integer)) }
      attr_reader :id

      sig { returns(T.nilable(String)) }
      attr_reader :expense_date

      sig { returns(T.nilable(String)) }
      attr_reader :category

      sig { returns(T.nilable(String)) }
      attr_reader :amount

      sig { returns(T.nilable(String)) }
      attr_reader :description

      sig { params(params: ActionController::Parameters).void }
      def initialize(params:)
        permitted_params = params.permit(
          :id,
          :expense_date,
          :category,
          :amount,
          :description
        )

        @id           = permitted_params[:id]&.to_i
        @expense_date = permitted_params[:expense_date]
        @category     = permitted_params[:category]
        @amount       = permitted_params[:amount]
        @description  = permitted_params[:description]
      end

    end
  end
end
