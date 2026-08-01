# typed: true

module Finance
  module Loans
    class AdminsCreateValidator

      include ActiveModel::Validations

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :borrower_name

      sig { returns(T.nilable(String)) }
      attr_reader :amount

      sig { returns(T.nilable(String)) }
      attr_reader :lent_on

      validates_presence_of(
        :borrower_name,
        :amount,
        :lent_on,
        message: '%{attribute} is required'
      )

      validates_numericality_of(
        :amount,
        greater_than: 0,
        message:      '%{attribute} must be greater than zero'
      )

      validate(
        :lent_on_date_valid?,
        if: -> { @lent_on.present? }
      )

      sig do
        params(request: Finance::Loans::AdminsCreateRequest)
          .void
      end
      def initialize(request:)
        @borrower_name = request.borrower_name
        @amount        = request.amount
        @lent_on       = request.lent_on
      end

      private

        sig { void }
        def lent_on_date_valid?
          match = lent_on.to_s.match(/\A(\d{4})-(\d{2})-(\d{2})\z/)

          unless match
            errors.add(:lent_on, 'Lent on must be in YYYY-MM-DD format')
            return
          end

          year, month, day = match.captures.map(&:to_i)

          unless Date.valid_date?(year, month, day)
            errors.add(:lent_on, 'Lent on must be a real calendar date')
          end
        end

    end
  end
end
