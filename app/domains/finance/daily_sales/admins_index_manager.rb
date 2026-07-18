# typed: true

module Finance
  module DailySales
    class AdminsIndexManager

      extend T::Sig

      sig do
        params(
          request: AdminsIndexRequest
        ).returns(ActiveRecord::Relation)
      end
      def self.execute(request:)
        validator = AdminsIndexValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when fetching daily sales',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        daily_sales = Finance::DailySale
          .where(status: Finance::DailySale.statuses[:active])

        if request.sale_date.present?
          daily_sales = daily_sales.where(sale_date: request.sale_date)
        end

        if request.order_by.present?
          daily_sales = daily_sales.order(
            validator.order_by.to_sym => validator.order_dir.to_sym
          )
        end

        return daily_sales
      end

    end
  end
end
