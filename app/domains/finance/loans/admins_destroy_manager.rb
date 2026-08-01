# typed: true

module Finance
  module Loans
    class AdminsDestroyManager

      extend T::Sig

      sig do
        params(
          request: Finance::Loans::AdminsDestroyRequest
        ).void
      end
      def self.execute(request:)
        loan = Finance::Loan.find_by!(
          id:     request.id,
          status: [
            Finance::Loan.statuses[:active],
            Finance::Loan.statuses[:repaid]
          ]
        )

        ActiveRecord::Base.transaction do
          loan.update!(status: Finance::Loan.statuses[:archived])
        end
      end

    end
  end
end
