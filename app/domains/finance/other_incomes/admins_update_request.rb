# typed: true

module Finance
  module OtherIncomes
    class AdminsUpdateRequest

      extend T::Sig

      sig { returns(T.nilable(Integer)) }
      attr_reader :id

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
          :id,
          :income_date,
          :source,
          :amount,
          :description
        )

        @id           = permitted_params[:id]&.to_i
        @income_date  = permitted_params[:income_date]
        @source       = permitted_params[:source]
        @amount       = permitted_params[:amount]
        @description  = permitted_params[:description]
      end

    end
  end
end
