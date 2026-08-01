# typed: true

module Finance
  module BankDeposits
    class AdminsDestroyRequest

      extend T::Sig

      sig { returns(T.nilable(Integer)) }
      attr_reader :id

      sig { params(params: ActionController::Parameters).void }
      def initialize(params:)
        permitted_params = params.permit(:id)
        @id              = permitted_params[:id]&.to_i
      end

    end
  end
end
