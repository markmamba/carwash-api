# typed: true

module Finance
  module DailySales
    class AdminsDestroyManager

      extend T::Sig

      sig do
        params(
          request: AdminsDestroyRequest
        ).void
      end
      def self.execute(request:)
        daily_sale = Finance::DailySale.find_by!(
          id:     request.id,
          status: Finance::DailySale.statuses[:active]
        )

        ActiveRecord::Base.transaction do
          daily_sale.update!(status: Finance::DailySale.statuses[:archived])
        end
      end

    end
  end
end
