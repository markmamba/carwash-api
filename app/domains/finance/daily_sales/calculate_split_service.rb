# typed: true

module Finance
  module DailySales
    class CalculateSplitService

      extend T::Sig

      sig { params(daily_sale: Finance::DailySale).void }
      def self.execute(daily_sale:)
        total_amount              = daily_sale.total_amount
        daily_sale.business_share = (total_amount * BigDecimal('0.60')).round(2)
        daily_sale.staff_share    = (total_amount * BigDecimal('0.40')).round(2)
      end

    end
  end
end
