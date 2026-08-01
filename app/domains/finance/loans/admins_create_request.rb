# typed: true

module Finance
  module Loans
    class AdminsCreateRequest

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :borrower_name

      sig { returns(T.nilable(String)) }
      attr_reader :amount

      sig { returns(T.nilable(String)) }
      attr_reader :lent_on

      sig { returns(T.nilable(String)) }
      attr_reader :notes

      sig { params(params: ActionController::Parameters).void }
      def initialize(params:)
        permitted_params = params.permit(
          :borrower_name,
          :amount,
          :lent_on,
          :notes
        )

        @borrower_name = permitted_params[:borrower_name]
        @amount        = permitted_params[:amount]
        @lent_on       = permitted_params[:lent_on]
        @notes         = permitted_params[:notes]
      end

    end
  end
end
