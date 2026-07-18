module Finance
  module DailySales
    class AdminsUpdateValidator

      include ActiveModel::Validations

      attr_reader(
        :sale_date,
        :plate_number,
        :car_type,
        :total_amount,
        :staff_name
      )

      validates_presence_of(
        :sale_date,
        :plate_number,
        :car_type,
        :total_amount,
        :staff_name,
        message: '%{attribute} is required'
      )

      validate :sale_date_valid?
      validate :total_amount_valid?

      def initialize(request:)
        @sale_date    = request.sale_date
        @plate_number = request.plate_number
        @car_type     = request.car_type
        @total_amount = request.total_amount
        @staff_name   = request.staff_name
      end

      private

        def sale_date_valid?
          return if sale_date.blank?

          Date.parse(sale_date)
        rescue ArgumentError
          errors.add(:sale_date, 'Sale date must be a valid date (YYYY-MM-DD)')
        end

        def total_amount_valid?
          return if total_amount.blank?

          parsed_amount = BigDecimal(total_amount.to_s)

          if parsed_amount <= 0
            errors.add(:total_amount, 'Total amount must be greater than zero')
          end
        rescue ArgumentError
          errors.add(:total_amount, 'Total amount must be a valid number')
        end

    end
  end
end
