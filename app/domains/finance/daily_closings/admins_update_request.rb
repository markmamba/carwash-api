# typed: true

module Finance
  module DailyClosings
    class AdminsUpdateRequest

      extend T::Sig

      sig { returns(T.nilable(Integer)) }
      attr_reader :id

      sig { returns(T.nilable(String)) }
      attr_reader :closing_date

      sig { returns(T.nilable(String)) }
      attr_reader :lunch_deduction

      sig { returns(T.nilable(String)) }
      attr_reader :notes

      sig { params(params: ActionController::Parameters).void }
      def initialize(params:)
        permitted_params = params.permit(
          :id,
          :closing_date,
          :lunch_deduction,
          :notes
        )

        @id              = permitted_params[:id]&.to_i
        @closing_date    = permitted_params[:closing_date]
        @lunch_deduction = permitted_params[:lunch_deduction]
        @notes           = permitted_params[:notes]
      end

    end
  end
end
