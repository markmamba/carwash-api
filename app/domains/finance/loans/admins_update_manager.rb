# typed: true

module Finance
  module Loans
    class AdminsUpdateManager

      extend T::Sig

      sig do
        params(
          request: Finance::Loans::AdminsUpdateRequest
        ).returns(
          Finance::Loan
        )
      end
      def self.execute(request:)
        loan = Finance::Loan.find_by!(
          id:     request.id,
          status: [
            Finance::Loan.statuses[:active],
            Finance::Loan.statuses[:repaid]
          ]
        )

        validator = AdminsUpdateValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when updating the loan',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        repaid_on = if request.status == Finance::Loan.statuses[:active]
          nil
        else
          request.repaid_on
        end

        loan.assign_attributes(
          borrower_name: request.borrower_name,
          amount:        request.amount,
          lent_on:       request.lent_on,
          repaid_on:     repaid_on,
          notes:         request.notes,
          status:        request.status
        )

        ActiveRecord::Base.transaction do
          loan.save!
        end

        return loan
      end

    end
  end
end
