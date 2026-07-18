# typed: true

module Finance
  module DailySales
    class AdminsShowManager

      extend T::Sig

      sig do
        params(
          request: AdminsShowRequest
        ).returns(
          Finance::DailySale
        )
      end
      def self.execute(request:)
        daily_sale = Finance::DailySale
          .includes(:admin_created_by)
          .find(request.id)

        return daily_sale
      end

    end
  end
end
