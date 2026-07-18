# typed: true

module Finance
  module DailyClosings
    class AdminsShowManager

      extend T::Sig

      sig do
        params(
          request: AdminsShowRequest
        ).returns(
          Finance::DailyClosing
        )
      end
      def self.execute(request:)
        daily_closing = Finance::DailyClosing
          .includes(:admin_created_by)
          .find(request.id)

        return daily_closing
      end

    end
  end
end
