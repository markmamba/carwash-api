require 'test_helper'

module Finance
  module Loans
    class AdminsUpdateValidatorTest < ActiveSupport::TestCase

      test 'requires repaid_on when status is repaid' do
        params = ActionController::Parameters.new(
          borrower_name: 'Juan Dela Cruz',
          amount:        '5000.00',
          lent_on:       Time.current.to_date.to_s,
          status:        'repaid'
        )

        request   = Finance::Loans::AdminsUpdateRequest.new(params: params)
        validator = Finance::Loans::AdminsUpdateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:repaid_on].present?
        assert_includes validator.errors.messages[:repaid_on], 'Repaid on is required when status is repaid'
      end

      test 'validates repaid_on is on or after lent_on' do
        params = ActionController::Parameters.new(
          borrower_name: 'Juan Dela Cruz',
          amount:        '5000.00',
          lent_on:       '2026-08-01',
          repaid_on:     '2026-07-01',
          status:        'repaid'
        )

        request   = Finance::Loans::AdminsUpdateRequest.new(params: params)
        validator = Finance::Loans::AdminsUpdateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:repaid_on].present?
        assert_includes validator.errors.messages[:repaid_on], 'Repaid on must be on or after lent on'
      end

    end
  end
end
