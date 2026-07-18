# typed: true

module Finance
  module DailyClosings
    class AdminsIndexValidator < BaseIndexValidator

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :closing_date

      sig { returns(T.nilable(String)) }
      attr_reader :closing_date_from

      sig { returns(T.nilable(String)) }
      attr_reader :closing_date_to

      validate :closing_date_valid?
      validate :closing_date_from_valid?
      validate :closing_date_to_valid?

      sig { params(request: AdminsIndexRequest).void }
      def initialize(request:)
        super(request: request)
        @closing_date      = request.closing_date
        @closing_date_from = request.closing_date_from
        @closing_date_to   = request.closing_date_to
      end

      private

        sig { returns(T::Array[String]) }
        def valid_order_columns
          [
            'id',
            'closing_date',
            'created_at',
            'updated_at'
          ]
        end

        sig { void }
        def closing_date_valid?
          validate_date_param(:closing_date, closing_date)
        end

        sig { void }
        def closing_date_from_valid?
          validate_date_param(:closing_date_from, closing_date_from)
        end

        sig { void }
        def closing_date_to_valid?
          validate_date_param(:closing_date_to, closing_date_to)
        end

        sig { params(field: Symbol, value: T.nilable(String)).void }
        def validate_date_param(field, value)
          return if value.blank?

          Date.parse(value)
        rescue ArgumentError
          errors.add(field, 'Must be a valid date (YYYY-MM-DD)')
        end

    end
  end
end
