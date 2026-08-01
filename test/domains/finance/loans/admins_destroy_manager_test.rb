require 'test_helper'

module Finance
  module Loans
    class AdminsDestroyManagerTest < ActiveSupport::TestCase

      setup do
        @finance_loan = ::Finance::Loan.create!(
          uuid:          SecureRandom.uuid,
          borrower_name: 'Juan Dela Cruz',
          amount:        '5000.00',
          lent_on:       Time.current.to_date.to_s,
          notes:         'Emergency personal loan'
        )
      end

      test 'archives loan when request is valid' do
        params  = ActionController::Parameters.new(id: @finance_loan.id)
        request = Finance::Loans::AdminsDestroyRequest.new(params: params)

        AdminsDestroyManager.execute(request: request)

        @finance_loan.reload
        assert_equal Finance::Loan.statuses[:archived], @finance_loan.status
      end

      test 'raises ActiveRecord::RecordNotFound when loan is already archived' do
        @finance_loan.update!(status: Finance::Loan.statuses[:archived])

        params  = ActionController::Parameters.new(id: @finance_loan.id)
        request = Finance::Loans::AdminsDestroyRequest.new(params: params)

        assert_raises(ActiveRecord::RecordNotFound) do
          AdminsDestroyManager.execute(request: request)
        end
      end

    end
  end
end
