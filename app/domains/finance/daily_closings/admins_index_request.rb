# typed: true

module Finance
  module DailyClosings
    class AdminsIndexRequest < BaseIndexRequest

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :closing_date

      sig { returns(T.nilable(String)) }
      attr_reader :closing_date_from

      sig { returns(T.nilable(String)) }
      attr_reader :closing_date_to

      private

        sig { returns(T::Array[Symbol]) }
        def custom_permitted_params()
          [
            :closing_date,
            :closing_date_from,
            :closing_date_to
          ]
        end

        def custom_params
          @closing_date      = @permitted_params[:closing_date]
          @closing_date_from = @permitted_params[:closing_date_from]
          @closing_date_to   = @permitted_params[:closing_date_to]
        end

    end
  end
end
