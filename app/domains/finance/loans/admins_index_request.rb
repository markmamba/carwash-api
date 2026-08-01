# typed: true

module Finance
  module Loans
    class AdminsIndexRequest < BaseIndexRequest

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :lent_on

      sig { returns(T.nilable(String)) }
      attr_reader :status

      private

        sig { returns(T::Array[Symbol]) }
        def custom_permitted_params()
          [
            :lent_on,
            :status
          ]
        end

        def custom_params
          @lent_on = @permitted_params[:lent_on]
          @status  = @permitted_params[:status]
        end

    end
  end
end
