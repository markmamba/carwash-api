# typed: true

module Finance
  module DailySales
    class AdminsCreateManager

      extend T::Sig

      sig do
        params(
          request:          AdminsCreateRequest,
          identities_admin: Identities::Admin
        ).returns(
          Finance::DailySale
        )
      end
      def self.execute(request:, identities_admin:)
        validator = AdminsCreateValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when creating the daily sale',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        daily_sale = Finance::DailySale.new(
          uuid:                SecureRandom.uuid,
          sale_date:           request.sale_date,
          plate_number:        request.plate_number,
          car_type:            request.car_type,
          total_amount:        request.total_amount,
          staff_name:          request.staff_name,
          notes:               request.notes,
          admin_created_by_id: identities_admin.id,
          status:              Finance::DailySale.statuses[:active]
        )

        ActiveRecord::Base.transaction do
          Finance::DailySales::CalculateSplitService.execute(daily_sale: daily_sale)
          daily_sale.save!
        end

        daily_sale
      end

    end
  end
end
