# typed: true

module Finance
  module DailyClosings
    class AdminsUpdateManager

      extend T::Sig

      sig do
        params(
          request: Finance::DailyClosings::AdminsUpdateRequest
        ).returns(
          Finance::DailyClosing
        )
      end
      def self.execute(request:)
        id = request.id

        if id.nil?
          raise Errors::ValidationError.new(
            message: 'DailyClosingID is required'
          )
        end

        daily_closing = Finance::DailyClosing.find(id)

        validator = Finance::DailyClosings::AdminsUpdateValidator.new(
          request:          request,
          daily_closing_id: daily_closing.id
        )

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when updating the daily closing',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        daily_closing.assign_attributes(
          closing_date:    request.closing_date,
          lunch_deduction: request.lunch_deduction,
          notes:           request.notes
        )

        ActiveRecord::Base.transaction do
          daily_closing.save!
        end

        return daily_closing
      end

    end
  end
end
