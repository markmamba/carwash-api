# typed: true

module Finance
  module DailyClosings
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
            title:    'There was an error when fetching daily closings',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        daily_closings = Finance::DailyClosing.all

        if request.closing_date.present?
          daily_closings = daily_closings.where(closing_date: request.closing_date)
        end

        if request.closing_date_from.present?
          daily_closings = daily_closings.where('closing_date >= ?', request.closing_date_from)
        end

        if request.closing_date_to.present?
          daily_closings = daily_closings.where('closing_date <= ?', request.closing_date_to)
        end

        if request.order_by.present?
          daily_closings = daily_closings.order(
            validator.order_by.to_sym => validator.order_dir.to_sym
          )
        end

        return daily_closings
      end

    end
  end
end
