# typed: true

module Finance
  module BankDeposits
    class AdminsUpdateRequest

      extend T::Sig

      sig { returns(T.nilable(Integer)) }
      attr_reader :id

      sig { returns(T.nilable(String)) }
      attr_reader :deposit_date

      sig { returns(T.nilable(String)) }
      attr_reader :amount

      sig { returns(T.nilable(String)) }
      attr_reader :reference

      sig { returns(T.nilable(String)) }
      attr_reader :notes

      sig { params(params: ActionController::Parameters).void }
      def initialize(params:)
        permitted_params = params.permit(
          :id,
          :deposit_date,
          :amount,
          :reference,
          :notes
        )

        @id           = permitted_params[:id]&.to_i
        @deposit_date = permitted_params[:deposit_date]
        @amount       = permitted_params[:amount]
        @reference    = permitted_params[:reference]
        @notes        = permitted_params[:notes]
      end

    end
  end
end
