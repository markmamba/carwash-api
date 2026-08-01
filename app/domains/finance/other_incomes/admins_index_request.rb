# typed: true

module Finance
  module OtherIncomes
    class AdminsIndexRequest < BaseIndexRequest

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :income_date

      private

        sig { returns(T::Array[Symbol]) }
        def custom_permitted_params()
          [
            :income_date
          ]
        end

        def custom_params
          @income_date = @permitted_params[:income_date]
        end

    end
  end
end
