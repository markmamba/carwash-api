require 'test_helper'

module Finance
  module Loans
    class AdminsRepayManagerTest < ActiveSupport::TestCase

      setup do
        @finance_loan = ::Finance::Loan.create!(
          uuid:          SecureRandom.uuid,
          borrower_name: 'Juan Dela Cruz',
          amount:        '5000.00',
          lent_on:       Time.current.to_date.to_s,
          notes:         'Emergency personal loan'
        )
      end

      test 'marks loan as repaid and returns the updated loan when request is valid' do
        params  = ActionController::Parameters.new(id: @finance_loan.id)
        request = Finance::Loans::AdminsRepayRequest.new(params: params)
        loan    = AdminsRepayManager.execute(request: request)

        assert_instance_of Finance::Loan, loan
        assert_equal @finance_loan.id, loan.id
        assert_equal Finance::Loan.statuses[:repaid], loan.status
        assert_equal Time.zone.today, loan.repaid_on

        @finance_loan.reload
        assert_equal Finance::Loan.statuses[:repaid], @finance_loan.status
        assert_equal Time.zone.today, @finance_loan.repaid_on
      end

      test 'raises Errors::ValidationError when loan is already repaid' do
        @finance_loan.update!(
          status:    Finance::Loan.statuses[:repaid],
          repaid_on: Date.current
        )

        params  = ActionController::Parameters.new(id: @finance_loan.id)
        request = Finance::Loans::AdminsRepayRequest.new(params: params)

        error = assert_raises(Errors::ValidationError) do
          AdminsRepayManager.execute(request: request)
        end

        assert_equal 'There was an error when repaying the loan', error.title
        assert_includes error.messages[:status], 'Loan must be active to repay'
      end

      test 'raises Errors::ValidationError when loan does not exist' do
        params  = ActionController::Parameters.new(id: 0)
        request = Finance::Loans::AdminsRepayRequest.new(params: params)

        error = assert_raises(Errors::ValidationError) do
          AdminsRepayManager.execute(request: request)
        end

        assert_equal 'There was an error when repaying the loan', error.title
        assert_includes error.messages[:id], 'Loan not found'
      end

      test 'raises Errors::ValidationError when lent on is in the future' do
        @finance_loan.update!(lent_on: Date.current + 1.day)

        params  = ActionController::Parameters.new(id: @finance_loan.id)
        request = Finance::Loans::AdminsRepayRequest.new(params: params)

        error = assert_raises(Errors::ValidationError) do
          AdminsRepayManager.execute(request: request)
        end

        assert_equal 'There was an error when repaying the loan', error.title
        assert_includes error.messages[:repaid_on], 'Repaid on must be on or after lent on'
      end

    end
  end
end
