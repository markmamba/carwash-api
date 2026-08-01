# typed: true

module Finance
  module DailySales
    class AdminsShowManager

      extend T::Sig

      sig do
        params(
          request: Finance::DailySales::AdminsShowRequest
        ).returns(
          Finance::DailySale
        )
      end
      def self.execute(request:)
        id = request.id

        if id.nil?
          raise Errors::ValidationError.new(
            message: 'DailySaleID is required'
          )
        end

        daily_sale = Finance::DailySale
          .includes(:admin_created_by)
          .find(id)

        return daily_sale
      end

    end
  end
end
