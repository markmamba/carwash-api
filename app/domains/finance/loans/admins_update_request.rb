# typed: true

module Finance
  module Loans
    class AdminsUpdateRequest

      extend T::Sig

      sig { returns(T.nilable(Integer)) }
      attr_reader :id

      sig { returns(T.nilable(String)) }
      attr_reader :borrower_name

      sig { returns(T.nilable(String)) }
      attr_reader :amount

      sig { returns(T.nilable(String)) }
      attr_reader :lent_on

      sig { returns(T.nilable(String)) }
      attr_reader :repaid_on

      sig { returns(T.nilable(String)) }
      attr_reader :notes

      sig { returns(T.nilable(String)) }
      attr_reader :status

      sig { params(params: ActionController::Parameters).void }
      def initialize(params:)
        permitted_params = params.permit(
          :id,
          :borrower_name,
          :amount,
          :lent_on,
          :repaid_on,
          :notes,
          :status
        )

        @id            = permitted_params[:id]&.to_i
        @borrower_name = permitted_params[:borrower_name]
        @amount        = permitted_params[:amount]
        @lent_on       = permitted_params[:lent_on]
        @repaid_on     = permitted_params[:repaid_on]
        @notes         = permitted_params[:notes]
        @status        = permitted_params[:status]
      end

    end
  end
end
