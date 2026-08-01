require 'test_helper'

module Finance
  module Loans
    class AdminsUpdateManagerTest < ActiveSupport::TestCase

      setup do
        @finance_loan = ::Finance::Loan.create!(
          uuid:          SecureRandom.uuid,
          borrower_name: 'Juan Dela Cruz',
          amount:        '5000.00',
          lent_on:       Time.current.to_date.to_s,
          notes:         'Emergency personal loan'
        )
      end

      test 'updates and returns the loan when request is valid' do
        repaid_on = (Date.current + 20.days).to_s

        params = ActionController::Parameters.new(
          id:            @finance_loan.id,
          borrower_name: 'Juan Dela Cruz',
          amount:        '5000.00',
          lent_on:       Time.current.to_date.to_s,
          repaid_on:     repaid_on,
          notes:         'Fully repaid via cash',
          status:        'repaid'
        )

        request = Finance::Loans::AdminsUpdateRequest.new(params: params)
        loan    = AdminsUpdateManager.execute(request: request)

        assert_instance_of Finance::Loan, loan
        assert_equal @finance_loan.id, loan.id
        assert_equal 'repaid', loan.status
        assert_equal Date.parse(repaid_on), loan.repaid_on
        assert_equal 'Fully repaid via cash', loan.notes
      end

      test 'clears repaid_on when status is set to active' do
        @finance_loan.update!(
          status:    Finance::Loan.statuses[:repaid],
          repaid_on: Date.current
        )

        params = ActionController::Parameters.new(
          id:            @finance_loan.id,
          borrower_name: 'Juan Dela Cruz',
          amount:        '5000.00',
          lent_on:       Time.current.to_date.to_s,
          notes:         'Reopened loan',
          status:        'active'
        )

        request = Finance::Loans::AdminsUpdateRequest.new(params: params)
        loan    = AdminsUpdateManager.execute(request: request)

        assert_equal 'active', loan.status
        assert_nil loan.repaid_on
      end

      test 'raises Errors::ValidationError when update request is invalid' do
        invalid_params = ActionController::Parameters.new(
          id:            @finance_loan.id,
          borrower_name: nil,
          amount:        '-50',
          lent_on:       nil,
          status:        'repaid'
        )

        request = Finance::Loans::AdminsUpdateRequest.new(params: invalid_params)

        error = assert_raises(Errors::ValidationError) do
          AdminsUpdateManager.execute(request: request)
        end

        assert_equal 'There was an error when updating the loan', error.title
        assert error.messages.present?
      end

    end
  end
end
