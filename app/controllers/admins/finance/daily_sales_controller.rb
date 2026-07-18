# typed: true

module Admins
  module Finance
    class DailySalesController < ::Admins::AuthenticatedController

      def create
        request    = ::Finance::DailySales::AdminsCreateRequest.new(params: params)
        daily_sale = ::Finance::DailySales::AdminsCreateManager.execute(
          request:          request,
          identities_admin: CurrentRequest.identities_admin
        )

        render(
          json:   ::Finance::AdminsDailySaleBaseSerializer.new.serialize_to_json(daily_sale),
          status: :created,
        )
      end

      def index
        request     = ::Finance::DailySales::AdminsIndexRequest.new(params: params)
        daily_sales = ::Finance::DailySales::AdminsIndexManager.execute(request: request)

        paginate_and_render(
          request:     request,
          collection:  daily_sales,
          serializer:  ::Finance::AdminsDailySaleBaseSerializer,
          object_name: 'daily_sales'
        )
      end

      def show
        request    = ::Finance::DailySales::AdminsShowRequest.new(params: params)
        daily_sale = ::Finance::DailySales::AdminsShowManager.execute(request: request)

        render(
          json:   ::Finance::AdminsDailySaleDetailSerializer.new.serialize_to_json(daily_sale),
          status: :ok,
        )
      end

      def update
        request    = ::Finance::DailySales::AdminsUpdateRequest.new(params: params)
        daily_sale = ::Finance::DailySales::AdminsUpdateManager.execute(request: request)

        render(
          json:   ::Finance::AdminsDailySaleBaseSerializer.new.serialize_to_json(daily_sale),
          status: :ok,
        )
      end

      def destroy
        request = ::Finance::DailySales::AdminsDestroyRequest.new(params: params)

        ::Finance::DailySales::AdminsDestroyManager.execute(request: request)

        render(
          json:   { message: 'Daily sale deleted successfully' },
          status: :ok
        )
      end

    end
  end
end
