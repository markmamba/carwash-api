class ApplicationController < ActionController::API

  include(Pagy::Backend)

  rescue_from(StandardError,                with: :standard_error) unless Rails.env.development?
  rescue_from(Errors::BaseError,            with: :base_error)
  rescue_from(ActiveRecord::RecordNotFound, with: :record_not_found)
  rescue_from(Pagy::OverflowError,          with: :pagy_page_overflow)

  private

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

    # Handle ActiveRecord::RecordNotFound errors
    #
    # @param error [ActiveRecord::RecordNotFound] The exception object raised when a record is not found.
    #
    # Renders a JSON response with:
    # - status_name: A symbol string representing the error type ("not_found").
    # - status: HTTP status code 404.
    # - messages: An array containing a descriptive error message including the missing model, primary key, and id.
    # - code: A machine-readable error code string ("record_not_found").
    # - title: A human-readable error title ("Record Not Found").
    # - debug_values: A hash containing the key and id for easier debugging.
    # - server: Always nil (placeholder for additional server info if needed).
    #
    # Responds with HTTP status 404 (Not Found).
    def record_not_found(error)
      print_error_locally(error)

      render(
        json:   {
          status_name:  'not_found',
          status:       404,
          messages:     [ "Couldn't find #{error.model} with #{error.primary_key}=#{error.id}" ],
          code:         'record_not_found',
          title:        'Record Not Found',
          debug_values: {
            error.primary_key => error.id
          },
          server:       nil
        },
        status: :not_found
      )
    end

    # Handles cases where a requested pagination page exceeds the available range.
    #
    # This method is typically used with the Pagy gem's `rescue_from` feature to catch
    # `Pagy::OverflowError` exceptions and return a standardized JSON response.
    #
    def pagy_page_overflow(error)
      print_error_locally(error)

      render(
        json:   {
          status:   'error',
          messages: [ 'Page out of range' ]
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
          messages:    [ 'An unexpected error occurred. Our team has been notified.' ],
          code:        'internal_server_error',
          title:       "We're sorry, something went wrong.",
          server:      'api'
        },
        status: :internal_server_error
      )
    end

end
