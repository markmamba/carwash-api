# typed: true

module Finance
  module Loans
    class AdminsCreateManager

      extend T::Sig

      sig do
        params(
          request:          Finance::Loans::AdminsCreateRequest,
          identities_admin: Identities::Admin
        ).returns(
          Finance::Loan
        )
      end
      def self.execute(request:, identities_admin:)
        validator = AdminsCreateValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when creating the loan',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        loan = Finance::Loan.new(
          uuid:                SecureRandom.uuid,
          borrower_name:       request.borrower_name,
          amount:              request.amount,
          lent_on:             request.lent_on,
          notes:               request.notes,
          admin_created_by_id: identities_admin.id,
          status:              Finance::Loan.statuses[:active]
        )

        ActiveRecord::Base.transaction do
          loan.save!
        end

        loan
      end

    end
  end
end
