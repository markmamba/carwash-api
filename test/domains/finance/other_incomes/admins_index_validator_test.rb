require 'test_helper'

module Finance
  module OtherIncomes
    class AdminsIndexValidatorTest < ActiveSupport::TestCase

      test 'is valid with proper parameters' do
        params = ActionController::Parameters.new(
          income_date: Date.current.to_s,
          order_by:    'income_date',
          order_dir:   'desc'
        )

        request   = Finance::OtherIncomes::AdminsIndexRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsIndexValidator.new(request: request)

        assert validator.valid?
        assert_empty validator.errors
      end

      test 'is valid when optional parameters are missing or blank' do
        params    = ActionController::Parameters.new
        request   = Finance::OtherIncomes::AdminsIndexRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsIndexValidator.new(request: request)

        assert validator.valid?
        assert_empty validator.errors
      end

      test 'is invalid when order_by is not an allowed column' do
        params = ActionController::Parameters.new(
          order_by: 'invalid_column'
        )

        request   = Finance::OtherIncomes::AdminsIndexRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsIndexValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:order_by].present?
      end

      test 'is invalid when order_dir is not asc or desc' do
        params = ActionController::Parameters.new(
          order_dir: 'invalid_direction'
        )

        request   = Finance::OtherIncomes::AdminsIndexRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsIndexValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:order_dir].present?
      end

      test 'is invalid when income_date format is malformed' do
        params = ActionController::Parameters.new(
          income_date: 'invalid-date-format'
        )

        request   = Finance::OtherIncomes::AdminsIndexRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsIndexValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:income_date].present?
        assert_includes validator.errors.messages[:income_date], 'Income date must be in YYYY-MM-DD format'
      end

      test 'is invalid when income_date is not a real calendar date' do
        params = ActionController::Parameters.new(
          income_date: '2026-02-31'
        )

        request   = Finance::OtherIncomes::AdminsIndexRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsIndexValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:income_date].present?
        assert_includes validator.errors.messages[:income_date], 'Income date must be a real calendar date'
      end

    end
  end
end
