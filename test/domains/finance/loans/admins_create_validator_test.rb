require 'test_helper'

module Finance
  module Loans
    class AdminsCreateValidatorTest < ActiveSupport::TestCase

      test 'validates borrower_name' do
        params = ActionController::Parameters.new(
          borrower_name: nil,
          amount:        '5000.00',
          lent_on:       Time.current.to_date.to_s
        )

        request   = Finance::Loans::AdminsCreateRequest.new(params: params)
        validator = Finance::Loans::AdminsCreateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:borrower_name].present?
        assert_includes validator.errors.messages[:borrower_name], 'Borrower name is required'
      end

      test 'validates amount is greater than zero' do
        params = ActionController::Parameters.new(
          borrower_name: 'Juan Dela Cruz',
          amount:        '-10.00',
          lent_on:       Time.current.to_date.to_s
        )

        request   = Finance::Loans::AdminsCreateRequest.new(params: params)
        validator = Finance::Loans::AdminsCreateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:amount].present?
        assert_includes validator.errors.messages[:amount], 'Amount must be greater than zero'
      end

      test 'validates lent_on is in YYYY-MM-DD format' do
        params = ActionController::Parameters.new(
          borrower_name: 'Juan Dela Cruz',
          amount:        '5000.00',
          lent_on:       'not-a-date'
        )

        request   = Finance::Loans::AdminsCreateRequest.new(params: params)
        validator = Finance::Loans::AdminsCreateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:lent_on].present?
        assert_includes validator.errors.messages[:lent_on], 'Lent on must be in YYYY-MM-DD format'
      end

    end
  end
end
