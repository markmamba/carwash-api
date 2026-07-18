# typed: true

module Finance
  module DailySales
    class AdminsIndexRequest < BaseIndexRequest

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :sale_date

      private

        sig { returns(T::Array[Symbol]) }
        def custom_permitted_params()
          [ :sale_date ]
        end

        def custom_params
          @sale_date = @permitted_params[:sale_date]
        end

    end
  end
end
