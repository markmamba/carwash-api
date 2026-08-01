# typed: true

module Finance
  module BankDeposits
    class AdminsDestroyManager

      extend T::Sig

      sig do
        params(
          request: Finance::BankDeposits::AdminsDestroyRequest
        ).void
      end
      def self.execute(request:)
        bank_deposit = Finance::BankDeposit.find_by!(
          id:     request.id,
          status: Finance::BankDeposit.statuses[:active]
        )

        ActiveRecord::Base.transaction do
          bank_deposit.update!(status: Finance::BankDeposit.statuses[:archived])
        end
      end

    end
  end
end
