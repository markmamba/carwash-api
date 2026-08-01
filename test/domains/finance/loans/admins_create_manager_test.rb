require 'test_helper'

module Finance
  module Loans
    class AdminsCreateManagerTest < ActiveSupport::TestCase

      setup do
        @admin = ::Identities::Admin.create!(
          uuid:     SecureRandom.uuid,
          email:    "admin_#{SecureRandom.hex(4)}@example.com",
          password: 'password123',
          status:   ::Identities::Admin.statuses[:active]
        )
      end

      test 'creates and returns a new loan when request is valid' do
        params = ActionController::Parameters.new(
          borrower_name: 'Juan Dela Cruz',
          amount:        '5000.00',
          lent_on:       Time.current.to_date.to_s,
          notes:         'Emergency personal loan'
        )

        request = Finance::Loans::AdminsCreateRequest.new(params: params)

        assert_difference 'Finance::Loan.count', 1 do
          loan = AdminsCreateManager.execute(
            request:          request,
            identities_admin: @admin
          )

          assert_instance_of Finance::Loan, loan
          assert_equal 'Juan Dela Cruz', loan.borrower_name
          assert_equal 5000.00, loan.amount
          assert_equal Date.current, loan.lent_on
          assert_equal 'Emergency personal loan', loan.notes
          assert_nil loan.repaid_on
          assert_equal @admin.id, loan.admin_created_by_id
          assert_equal 'active', loan.status
          assert_predicate loan, :persisted?
        end
      end

      test 'raises Errors::ValidationError when request is invalid' do
        params = ActionController::Parameters.new(
          borrower_name: nil,
          amount:        '-10.00',
          lent_on:       nil,
          notes:         nil
        )

        request = Finance::Loans::AdminsCreateRequest.new(params: params)

        assert_no_difference 'Finance::Loan.count' do
          error = assert_raises(Errors::ValidationError) do
            AdminsCreateManager.execute(
              request:          request,
              identities_admin: @admin
            )
          end

          assert_equal 'There was an error when creating the loan', error.title
          assert error.messages.present?
        end
      end

    end
  end
end
