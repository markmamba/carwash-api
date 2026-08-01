# typed: true

module Finance
  module BankDeposits
    class AdminsUpdateValidator

      include ActiveModel::Validations

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :deposit_date

      sig { returns(T.nilable(String)) }
      attr_reader :amount

      validates_presence_of(
        :deposit_date,
        :amount,
        message: '%{attribute} is required'
      )

      validates_numericality_of(
        :amount,
        greater_than: 0,
        message:      '%{attribute} must be greater than zero'
      )

      validate :deposit_date_valid?

      sig do
        params(request: Finance::BankDeposits::AdminsUpdateRequest)
          .void
      end
      def initialize(request:)
        @deposit_date = request.deposit_date
        @amount       = request.amount
      end

      private

        def deposit_date_valid?
          return if deposit_date.blank?

          match = deposit_date.to_s.match(/\A(\d{4})-(\d{2})-(\d{2})\z/)

          unless match
            errors.add(:deposit_date, 'Deposit date must be in YYYY-MM-DD format')
            return
          end

          year, month, day = match.captures.map(&:to_i)
          unless Date.valid_date?(year, month, day)
            errors.add(:deposit_date, 'Deposit date must be a real calendar date')
          end
        end

    end
  end
end
