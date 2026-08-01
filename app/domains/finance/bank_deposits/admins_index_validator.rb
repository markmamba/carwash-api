# typed: true

module Finance
  module BankDeposits
    class AdminsIndexValidator < BaseIndexValidator

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :deposit_date

      validate :deposit_date_valid?

      sig { params(request: Finance::BankDeposits::AdminsIndexRequest).void }
      def initialize(request:)
        super(request: request)
        @deposit_date = request.deposit_date
      end

      private

        sig { returns(T::Array[String]) }
        def valid_order_columns
          [
            'id',
            'deposit_date',
            'amount',
            'created_at',
            'updated_at'
          ]
        end

        sig { void }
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
