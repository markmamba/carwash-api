# typed: true

module Finance
  module Loans
    class AdminsUpdateValidator

      include ActiveModel::Validations

      extend T::Sig

      DATE_REGEX = /\A(\d{4})-(\d{2})-(\d{2})\z/

      sig { returns(T.nilable(String)) }
      attr_reader :borrower_name

      sig { returns(T.nilable(String)) }
      attr_reader :amount

      sig { returns(T.nilable(String)) }
      attr_reader :lent_on

      sig { returns(T.nilable(String)) }
      attr_reader :repaid_on

      sig { returns(T.nilable(String)) }
      attr_reader :status

      validates_presence_of(
        :borrower_name,
        :amount,
        :lent_on,
        :status,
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

      validate(
        :repaid_on_date_valid?,
        if: -> { @repaid_on.present? }
      )

      validate(
        :status_valid?,
        if: -> { @status.present? }
      )

      validate(
        :repaid_on_required_when_repaid?,
        if: -> { @status == Finance::Loan.statuses[:repaid] }
      )

      sig do
        params(request: Finance::Loans::AdminsUpdateRequest)
          .void
      end
      def initialize(request:)
        @borrower_name = request.borrower_name
        @amount        = request.amount
        @lent_on       = request.lent_on
        @repaid_on     = request.repaid_on
        @status        = request.status
      end

      private

        sig { void }
        def lent_on_date_valid?
          match = lent_on.to_s.match(DATE_REGEX)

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
        def repaid_on_date_valid?
          match = repaid_on.to_s.match(DATE_REGEX)

          unless match
            errors.add(:repaid_on, 'Repaid on must be in YYYY-MM-DD format')
            return
          end

          year, month, day = match.captures.map(&:to_i)

          unless Date.valid_date?(year, month, day)
            errors.add(:repaid_on, 'Repaid on must be a real calendar date')
          end

          return if lent_on.blank? || errors[:lent_on].present?

          lent_on_date   = Date.parse(lent_on.to_s)
          repaid_on_date = Date.parse(repaid_on.to_s)

          if repaid_on_date < lent_on_date
            errors.add(:repaid_on, 'Repaid on must be on or after lent on')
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

        sig { void }
        def repaid_on_required_when_repaid?
          if repaid_on.blank?
            errors.add(:repaid_on, 'Repaid on is required when status is repaid')
          end
        end

    end
  end
end
