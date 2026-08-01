# typed: true

module Finance
  module BankDeposits
    class AdminsIndexRequest < BaseIndexRequest

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :deposit_date

      private

        sig { returns(T::Array[Symbol]) }
        def custom_permitted_params()
          [
            :deposit_date
          ]
        end

        def custom_params
          @deposit_date = @permitted_params[:deposit_date]
        end

    end
  end
end
