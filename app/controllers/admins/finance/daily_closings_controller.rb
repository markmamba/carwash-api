# typed: true

module Admins
  module Finance
    class DailyClosingsController < ::Admins::AuthenticatedController

      def create
        request       = ::Finance::DailyClosings::AdminsCreateRequest.new(params: params)
        daily_closing = ::Finance::DailyClosings::AdminsCreateManager.execute(
          request:          request,
          identities_admin: CurrentRequest.identities_admin
        )

        render(
          json:   ::Finance::AdminsDailyClosingBaseSerializer.new.serialize_to_json(daily_closing),
          status: :created,
        )
      end

      def index
        request         = ::Finance::DailyClosings::AdminsIndexRequest.new(params: params)
        daily_closings  = ::Finance::DailyClosings::AdminsIndexManager.execute(request: request)

        paginate_and_render(
          request:     request,
          collection:  daily_closings,
          serializer:  ::Finance::AdminsDailyClosingBaseSerializer,
          object_name: 'daily_closings'
        )
      end

      def show
        request       = ::Finance::DailyClosings::AdminsShowRequest.new(params: params)
        daily_closing = ::Finance::DailyClosings::AdminsShowManager.execute(request: request)

        render(
          json:   ::Finance::AdminsDailyClosingDetailSerializer.new.serialize_to_json(daily_closing),
          status: :ok,
        )
      end

      def update
        request       = ::Finance::DailyClosings::AdminsUpdateRequest.new(params: params)
        daily_closing = ::Finance::DailyClosings::AdminsUpdateManager.execute(request: request)

        render(
          json:   ::Finance::AdminsDailyClosingBaseSerializer.new.serialize_to_json(daily_closing),
          status: :ok,
        )
      end

    end
  end
end
