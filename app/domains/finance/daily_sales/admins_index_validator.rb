# typed: true

module Finance
  module DailySales
    class AdminsIndexValidator < BaseIndexValidator

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :sale_date

      validate :sale_date_valid?

      sig { params(request: AdminsIndexRequest).void }
      def initialize(request:)
        super(request: request)
        @sale_date = request.sale_date
      end

      private

        sig { returns(T::Array[String]) }
        def valid_order_columns
          [
            'id',
            'sale_date',
            'created_at',
            'updated_at'
          ]
        end

        sig { void }
        def sale_date_valid?
          return if sale_date.blank?

          Date.parse(sale_date)
        rescue ArgumentError
          errors.add(:sale_date, 'Sale date must be a valid date (YYYY-MM-DD)')
        end

    end
  end
end
