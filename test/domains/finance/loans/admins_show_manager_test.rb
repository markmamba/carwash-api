require 'test_helper'

module Finance
  module Loans
    class AdminsShowManagerTest < ActiveSupport::TestCase

      setup do
        @finance_loan = ::Finance::Loan.create!(
          uuid:          SecureRandom.uuid,
          borrower_name: 'Juan Dela Cruz',
          amount:        '5000.00',
          lent_on:       Time.current.to_date.to_s,
          notes:         'Emergency personal loan'
        )
      end

      test 'returns the loan when request is valid' do
        params  = ActionController::Parameters.new(id: @finance_loan.id)
        request = Finance::Loans::AdminsShowRequest.new(params: params)
        loan    = AdminsShowManager.execute(request: request)

        assert_instance_of Finance::Loan, loan
        assert_equal @finance_loan.id, loan.id
        assert_equal @finance_loan.borrower_name, loan.borrower_name
      end

      test 'raises ActiveRecord::RecordNotFound when loan is not found' do
        params  = ActionController::Parameters.new(id: 999999)
        request = Finance::Loans::AdminsShowRequest.new(params: params)

        assert_raises(ActiveRecord::RecordNotFound) do
          AdminsShowManager.execute(request: request)
        end
      end

    end
  end
end
