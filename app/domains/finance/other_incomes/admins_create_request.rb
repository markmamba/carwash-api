# typed: true

module Finance
  module OtherIncomes
    class AdminsCreateRequest

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :income_date

      sig { returns(T.nilable(String)) }
      attr_reader :source

      sig { returns(T.nilable(String)) }
      attr_reader :amount

      sig { returns(T.nilable(String)) }
      attr_reader :description

      sig { params(params: ActionController::Parameters).void }
      def initialize(params:)
        permitted_params = params.permit(
          :income_date,
          :source,
          :amount,
          :description
        )

        @income_date  = permitted_params[:income_date]
        @source       = permitted_params[:source]
        @amount       = permitted_params[:amount]
        @description  = permitted_params[:description]
      end

    end
  end
end
