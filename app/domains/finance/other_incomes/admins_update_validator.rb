# typed: true

module Finance
  module OtherIncomes
    class AdminsUpdateValidator

      include ActiveModel::Validations

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :income_date

      sig { returns(T.nilable(String)) }
      attr_reader :source

      sig { returns(T.nilable(String)) }
      attr_reader :amount

      validates_presence_of(
        :income_date,
        :source,
        :amount,
        message: '%{attribute} is required'
      )

      validates_numericality_of(
        :amount,
        greater_than: 0,
        message:      '%{attribute} must be greater than zero'
      )

      validate :income_date_valid?

      sig do
        params(request: Finance::OtherIncomes::AdminsUpdateRequest)
          .void
      end
      def initialize(request:)
        @income_date = request.income_date
        @source      = request.source
        @amount      = request.amount
      end

      private

        def income_date_valid?
          return if income_date.blank?

          match = income_date.to_s.match(/\A(\d{4})-(\d{2})-(\d{2})\z/)

          unless match
            errors.add(:income_date, 'Income date must be in YYYY-MM-DD format')
            return
          end

          year, month, day = match.captures.map(&:to_i)
          unless Date.valid_date?(year, month, day)
            errors.add(:income_date, 'Income date must be a real calendar date')
          end
        end

    end
  end
end
