# typed: true

module Finance
  module BankDeposits
    class AdminsShowManager

      extend T::Sig

      sig do
        params(
          request: Finance::BankDeposits::AdminsShowRequest
        ).returns(
          Finance::BankDeposit
        )
      end
      def self.execute(request:)
        id = request.id

        if id.nil?
          raise Errors::ValidationError.new(
            message: 'BankDepositID is required'
          )
        end

        bank_deposit = Finance::BankDeposit
          .includes(:admin_created_by)
          .find(id)

        return bank_deposit
      end

    end
  end
end
