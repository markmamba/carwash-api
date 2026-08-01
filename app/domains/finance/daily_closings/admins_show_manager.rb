# typed: true

module Finance
  module DailyClosings
    class AdminsShowManager

      extend T::Sig

      sig do
        params(
          request: Finance::DailyClosings::AdminsShowRequest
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

        daily_closing = Finance::DailyClosing
          .includes(:admin_created_by)
          .find(id)

        return daily_closing
      end

    end
  end
end
