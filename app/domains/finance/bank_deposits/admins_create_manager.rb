# typed: true

module Finance
  module BankDeposits
    class AdminsCreateManager

      extend T::Sig

      sig do
        params(
          request:          Finance::BankDeposits::AdminsCreateRequest,
          identities_admin: Identities::Admin
        ).returns(
          Finance::BankDeposit
        )
      end
      def self.execute(request:, identities_admin:)
        validator = AdminsCreateValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when creating the bank deposit',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        bank_deposit = Finance::BankDeposit.new(
          uuid:                SecureRandom.uuid,
          deposit_date:        request.deposit_date,
          amount:              request.amount,
          reference:           request.reference,
          notes:               request.notes,
          admin_created_by_id: identities_admin.id,
          status:              Finance::BankDeposit.statuses[:active]
        )

        ActiveRecord::Base.transaction do
          bank_deposit.save!
        end

        bank_deposit
      end

    end
  end
end
