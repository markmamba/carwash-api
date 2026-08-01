# typed: true

module Finance
  module BankDeposits
    class AdminsIndexManager

      extend T::Sig

      sig do
        params(
          request: Finance::BankDeposits::AdminsIndexRequest
        ).returns(ActiveRecord::Relation)
      end
      def self.execute(request:)
        validator = AdminsIndexValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when fetching bank deposits',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        bank_deposits = Finance::BankDeposit
          .where(status: Finance::BankDeposit.statuses[:active])

        if request.deposit_date.present?
          bank_deposits = bank_deposits.where(deposit_date: request.deposit_date)
        end

        if request.order_by.present?
          bank_deposits = bank_deposits.order(
            validator.order_by.to_sym => validator.order_dir.to_sym
          )
        end

        return bank_deposits
      end

    end
  end
end
