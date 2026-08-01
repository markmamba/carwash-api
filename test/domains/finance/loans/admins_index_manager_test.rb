require 'test_helper'

module Finance
  module Loans
    class AdminsIndexManagerTest < ActiveSupport::TestCase

      setup do
        @finance_loan = ::Finance::Loan.create!(
          uuid:          SecureRandom.uuid,
          borrower_name: 'Juan Dela Cruz',
          amount:        '5000.00',
          lent_on:       Time.current.to_date.to_s,
          notes:         'Emergency personal loan'
        )
      end

      test 'returns loans when request is valid' do
        params = ActionController::Parameters.new(
          lent_on:   Time.current.to_date.to_s,
          order_by:  'lent_on',
          order_dir: 'desc'
        )

        request = Finance::Loans::AdminsIndexRequest.new(params: params)
        loans   = AdminsIndexManager.execute(request: request)

        assert_kind_of ActiveRecord::Relation, loans
        assert_equal 1, loans.count
        assert_equal @finance_loan.id, loans.first.id
        assert_equal @finance_loan.borrower_name, loans.first.borrower_name
        assert_equal @finance_loan.amount, loans.first.amount
      end

      test 'excludes archived loans' do
        @finance_loan.update!(status: Finance::Loan.statuses[:archived])

        params  = ActionController::Parameters.new
        request = Finance::Loans::AdminsIndexRequest.new(params: params)
        loans   = AdminsIndexManager.execute(request: request)

        assert_empty loans
      end

      test 'raises Errors::ValidationError when request is invalid' do
        params = ActionController::Parameters.new(
          order_by:  'lent_on',
          order_dir: 'invalid_direction'
        )

        request = Finance::Loans::AdminsIndexRequest.new(params: params)

        error = assert_raises(Errors::ValidationError) do
          AdminsIndexManager.execute(request: request)
        end

        assert_equal 'There was an error when fetching loans', error.title
        assert error.messages.present?
      end

    end
  end
end
