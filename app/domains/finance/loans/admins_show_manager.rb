# typed: true

module Finance
  module Loans
    class AdminsShowManager

      extend T::Sig

      sig do
        params(
          request: Finance::Loans::AdminsShowRequest
        ).returns(
          Finance::Loan
        )
      end
      def self.execute(request:)
        id = request.id

        if id.nil?
          raise Errors::ValidationError.new(
            message: 'LoanID is required'
          )
        end

        loan = Finance::Loan
          .includes(:admin_created_by)
          .find_by!(id: id)

        return loan
      end

    end
  end
end
