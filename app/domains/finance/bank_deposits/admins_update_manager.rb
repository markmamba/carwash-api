# typed: true

module Finance
  module BankDeposits
    class AdminsUpdateManager

      extend T::Sig

      sig do
        params(
          request: Finance::BankDeposits::AdminsUpdateRequest
        ).returns(
          Finance::BankDeposit
        )
      end
      def self.execute(request:)
        bank_deposit = Finance::BankDeposit.find_by!(
          id:     request.id,
          status: Finance::BankDeposit.statuses[:active]
        )

        validator = AdminsUpdateValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when updating the bank deposit',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        bank_deposit.assign_attributes(
          deposit_date: request.deposit_date,
          amount:       request.amount,
          reference:    request.reference,
          notes:        request.notes
        )

        ActiveRecord::Base.transaction do
          bank_deposit.save!
        end

        return bank_deposit
      end

    end
  end
end
