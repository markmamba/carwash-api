# typed: true

module Finance
  module DailySales
    class AdminsCreateRequest

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :sale_date

      sig { returns(T.nilable(String)) }
      attr_reader :plate_number

      sig { returns(T.nilable(String)) }
      attr_reader :car_type

      sig { returns(T.nilable(String)) }
      attr_reader :total_amount

      sig { returns(T.nilable(String)) }
      attr_reader :staff_name

      sig { returns(T.nilable(String)) }
      attr_reader :notes

      sig { params(params: ActionController::Parameters).void }
      def initialize(params:)
        permitted_params = params.permit(
          :sale_date,
          :plate_number,
          :car_type,
          :total_amount,
          :staff_name,
          :notes
        )

        @sale_date    = permitted_params[:sale_date]
        @plate_number = permitted_params[:plate_number]
        @car_type     = permitted_params[:car_type]
        @total_amount = permitted_params[:total_amount]
        @staff_name   = permitted_params[:staff_name]
        @notes        = permitted_params[:notes]
      end

    end
  end
end
