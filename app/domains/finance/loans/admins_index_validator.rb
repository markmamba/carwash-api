# typed: true

module Finance
  module Loans
    class AdminsIndexValidator < BaseIndexValidator

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :lent_on

      sig { returns(T.nilable(String)) }
      attr_reader :status

      validate(
        :lent_on_date_valid?,
        if: -> { @lent_on.present? }
      )

      validate(
        :status_valid?,
        if: -> { @status.present? }
      )

      sig { params(request: Finance::Loans::AdminsIndexRequest).void }
      def initialize(request:)
        super(request: request)
        @lent_on = request.lent_on
        @status  = request.status
      end

      private

        sig { returns(T::Array[String]) }
        def valid_order_columns
          [
            'id',
            'borrower_name',
            'amount',
            'lent_on',
            'repaid_on',
            'status',
            'created_at',
            'updated_at'
          ]
        end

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

        sig { void }
        def status_valid?
          valid_statuses = [
            Finance::Loan.statuses[:active],
            Finance::Loan.statuses[:repaid]
          ]

          unless valid_statuses.include?(status)
            errors.add(:status, 'Status must be active or repaid')
          end
        end

    end
  end
end
