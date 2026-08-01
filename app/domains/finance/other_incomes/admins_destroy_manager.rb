# typed: true

module Finance
  module OtherIncomes
    class AdminsDestroyManager

      extend T::Sig

      sig do
        params(
          request: Finance::OtherIncomes::AdminsDestroyRequest
        ).void
      end
      def self.execute(request:)
        other_income = Finance::OtherIncome.find_by!(
          id:     request.id,
          status: Finance::OtherIncome.statuses[:active]
        )

        ActiveRecord::Base.transaction do
          other_income.update!(status: Finance::OtherIncome.statuses[:archived])
        end
      end

    end
  end
end
