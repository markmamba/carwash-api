# typed: true

module Finance
  module Loans
    class AdminsRepayValidator

      include ActiveModel::Validations

      extend T::Sig

      sig { returns(T.nilable(Finance::Loan)) }
      attr_reader :loan

      validate :loan_exists?

      validate(
        :loan_status_active?,
        if: -> { @loan.present? }
      )

      validate(
        :repaid_on_on_or_after_lent_on?,
        if: -> { @loan.present? }
      )

      sig do
        params(
          request: Finance::Loans::AdminsRepayRequest,
          loan:    T.nilable(Finance::Loan)
        ).void
      end
      def initialize(request:, loan:)
        @request = request
        @loan    = loan
      end

      private

        sig { void }
        def loan_exists?
          if loan.nil?
            errors.add(:id, 'Loan not found')
          end
        end

        sig { void }
        def loan_status_active?
          current_loan = loan

          return if current_loan.nil?

          unless current_loan.status == Finance::Loan.statuses[:active]
            errors.add(:status, 'Loan must be active to repay')
          end
        end

        sig { void }
        def repaid_on_on_or_after_lent_on?
          current_loan = loan

          return if current_loan.nil?

          if Time.zone.today < current_loan.lent_on
            errors.add(:repaid_on, 'Repaid on must be on or after lent on')
          end
        end

    end
  end
end
