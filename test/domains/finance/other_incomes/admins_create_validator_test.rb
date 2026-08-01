require 'test_helper'

module Finance
  module OtherIncomes
    class AdminsCreateValidatorTest < ActiveSupport::TestCase

      test 'validates income_date' do
        params = ActionController::Parameters.new(
          income_date: nil,
          source:      'Consulting',
          amount:      '150.00',
          description: 'Q3 Advisory Fee'
        )

        request   = Finance::OtherIncomes::AdminsCreateRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsCreateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:income_date].present?
        assert_includes validator.errors.messages[:income_date], 'Income date is required'
      end

      test 'validates source' do
        params = ActionController::Parameters.new(
          income_date: Time.current.to_date.to_s,
          source:      nil,
          amount:      '150.00',
          description: 'Q3 Advisory Fee'
        )

        request   = Finance::OtherIncomes::AdminsCreateRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsCreateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:source].present?
        assert_includes validator.errors.messages[:source], 'Source is required'
      end

      test 'validates amount' do
        params = ActionController::Parameters.new(
          income_date: Time.current.to_date.to_s,
          source:      'Consulting',
          amount:      nil,
          description: 'Q3 Advisory Fee'
        )

        request   = Finance::OtherIncomes::AdminsCreateRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsCreateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:amount].present?
        assert_includes validator.errors.messages[:amount], 'Amount is required'
      end

      test 'validates amount is greater than zero' do
        params = ActionController::Parameters.new(
          income_date: Time.current.to_date.to_s,
          source:      'Consulting',
          amount:      '-10.00',
          description: 'Q3 Advisory Fee'
        )

        request   = Finance::OtherIncomes::AdminsCreateRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsCreateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:amount].present?
        assert_includes validator.errors.messages[:amount], 'Amount must be greater than zero'
      end

      test 'validates income_date is in YYYY-MM-DD format' do
        params = ActionController::Parameters.new(
          income_date: 'not-a-date',
          source:      'Consulting',
          amount:      '150.00',
          description: 'Q3 Advisory Fee'
        )

        request   = Finance::OtherIncomes::AdminsCreateRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsCreateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:income_date].present?
        assert_includes validator.errors.messages[:income_date], 'Income date must be in YYYY-MM-DD format'
      end

      test 'validates income_date is a real calendar date' do
        params = ActionController::Parameters.new(
          income_date: '2026-02-31',
          source:      'Consulting',
          amount:      '150.00',
          description: 'Q3 Advisory Fee'
        )

        request   = Finance::OtherIncomes::AdminsCreateRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsCreateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:income_date].present?
        assert_includes validator.errors.messages[:income_date], 'Income date must be a real calendar date'
      end

    end
  end
end
