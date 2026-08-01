# typed: true

module Finance
  module Loans
    class AdminsRepayManager

      extend T::Sig

      sig do
        params(
          request: Finance::Loans::AdminsRepayRequest
        ).returns(
          Finance::Loan
        )
      end
      def self.execute(request:)
        loan      = Finance::Loan.find_by(id: request.id)
        validator = AdminsRepayValidator.new(request: request, loan: loan)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when repaying the loan',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        repaid_loan = T.must(loan)

        ActiveRecord::Base.transaction do
          repaid_loan.update!(
            status:    Finance::Loan.statuses[:repaid],
            repaid_on: Time.zone.today
          )
        end

        return repaid_loan
      end

    end
  end
end
