require 'test_helper'

module Finance
  module Loans
    class AdminsIndexValidatorTest < ActiveSupport::TestCase

      test 'is valid with proper parameters' do
        params = ActionController::Parameters.new(
          lent_on:   Date.current.to_s,
          status:    'active',
          order_by:  'lent_on',
          order_dir: 'desc'
        )

        request   = Finance::Loans::AdminsIndexRequest.new(params: params)
        validator = Finance::Loans::AdminsIndexValidator.new(request: request)

        assert validator.valid?
        assert_empty validator.errors
      end

      test 'is invalid when status is archived' do
        params = ActionController::Parameters.new(
          status: 'archived'
        )

        request   = Finance::Loans::AdminsIndexRequest.new(params: params)
        validator = Finance::Loans::AdminsIndexValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:status].present?
        assert_includes validator.errors.messages[:status], 'Status must be active or repaid'
      end

      test 'is invalid when lent_on format is malformed' do
        params = ActionController::Parameters.new(
          lent_on: 'invalid-date-format'
        )

        request   = Finance::Loans::AdminsIndexRequest.new(params: params)
        validator = Finance::Loans::AdminsIndexValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:lent_on].present?
        assert_includes validator.errors.messages[:lent_on], 'Lent on must be in YYYY-MM-DD format'
      end

    end
  end
end
