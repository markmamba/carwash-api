class ApplicationController < ActionController::API

  include(Pagy::Backend)
  include(PaginationHelper)

  rescue_from(StandardError,                with: :standard_error) unless Rails.env.development?
  rescue_from(Errors::BaseError,            with: :base_error)
  rescue_from(ActiveRecord::RecordNotFound, with: :record_not_found)
  rescue_from(Pagy::OverflowError,          with: :pagy_page_overflow)

  def base_error(error)
    print_error_locally(error)

    status = error.status
    render(
      json:   {
        status_name: error.status_name,
        status:      status,
        messages:    error.messages,
        code:        error.code,
        title:       error.title,
        server:      error.server
      },
      status: status
    )
  end

  def record_not_found(error)
    print_error_locally(error)

    render(
      json:   {
        status_name: 'not_found',
        status:      404,
        messages:    {
          base: [ "Couldn't find #{error.model} with #{error.primary_key}=#{error.id}" ]
        },
        code:        'record_not_found',
        title:       'Record Not Found',
        server:      'api'
      },
      status: :not_found
    )
  end

  def pagy_page_overflow(error)
    print_error_locally(error)

    render(
      json:   {
        status_name: 'not_found',
        status:      404,
        messages:    {
          page: [ 'Page out of range' ]
        },
        code:        'pagy_page_overflow',
        title:       'Page Not Found',
        server:      'api'
      },
      status: :not_found
    )
  end

  def standard_error(error)
    print_error_locally(error)

    render(
      json:   {
        status_name: 'internal_server_error',
        status:      500,
        messages:    {
          base: [ 'An unexpected error occurred. Please try again later.' ]
        },
        code:        'internal_server_error',
        title:       "We're sorry, something went wrong.",
        server:      'api'
      },
      status: :internal_server_error
    )
  end

  private

    def print_error_locally(error)
      if Rails.env.development?
        Rails.logger.error "\n\n[ERROR] #{error.class}: #{error.message}"
        Rails.logger.error error.backtrace.join("\n") if error.backtrace
      end
    end

end
