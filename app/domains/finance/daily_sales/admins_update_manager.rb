# typed: true

module Finance
  module DailySales
    class AdminsUpdateManager

      extend T::Sig

      sig do
        params(
          request: AdminsUpdateRequest
        ).returns(
          Finance::DailySale
        )
      end
      def self.execute(request:)
        daily_sale = Finance::DailySale.find_by!(
          id:     request.id,
          status: Finance::DailySale.statuses[:active]
        )

        validator = AdminsUpdateValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when updating the daily sale',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        daily_sale.assign_attributes(
          sale_date:    request.sale_date,
          plate_number: request.plate_number,
          car_type:     request.car_type,
          total_amount: request.total_amount,
          staff_name:   request.staff_name,
          notes:        request.notes
        )

        ActiveRecord::Base.transaction do
          Finance::DailySales::CalculateSplitService.execute(daily_sale: daily_sale)
          daily_sale.save!
        end

        return daily_sale
      end

    end
  end
end
