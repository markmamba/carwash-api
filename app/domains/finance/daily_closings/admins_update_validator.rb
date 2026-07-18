module Finance
  module DailyClosings
    class AdminsUpdateValidator

      include ActiveModel::Validations

      attr_reader(
        :daily_closing_id,
        :closing_date,
        :lunch_deduction
      )

      validates_presence_of(
        :closing_date,
        :lunch_deduction,
        message: '%{attribute} is required'
      )

      validate :closing_date_valid?
      validate :closing_date_unique?
      validate :lunch_deduction_valid?

      def initialize(request:, daily_closing_id:)
        @daily_closing_id = daily_closing_id
        @closing_date     = request.closing_date
        @lunch_deduction  = request.lunch_deduction
      end

      private

        def closing_date_valid?
          return if closing_date.blank?

          Date.parse(closing_date)
        rescue ArgumentError
          errors.add(:closing_date, 'Closing date must be a valid date (YYYY-MM-DD)')
        end

        def closing_date_unique?
          return if closing_date.blank?
          return if errors[:closing_date].any?

          existing = Finance::DailyClosing
            .where(closing_date: closing_date)
            .where.not(id: daily_closing_id)

          if existing.exists?
            errors.add(:closing_date, 'A daily closing already exists for this date')
          end
        end

        def lunch_deduction_valid?
          return if lunch_deduction.blank?

          parsed_amount = BigDecimal(lunch_deduction.to_s)

          if parsed_amount.negative?
            errors.add(:lunch_deduction, 'Lunch deduction cannot be negative')
          end
        rescue ArgumentError
          errors.add(:lunch_deduction, 'Lunch deduction must be a valid number')
        end

    end
  end
end
