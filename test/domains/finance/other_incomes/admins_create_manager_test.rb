require 'test_helper'

module Finance
  module OtherIncomes
    class AdminsCreateManagerTest < ActiveSupport::TestCase

      setup do
        @admin = ::Identities::Admin.create!(
          uuid:     SecureRandom.uuid,
          email:    "admin_#{SecureRandom.hex(4)}@example.com",
          password: 'password123',
          status:   ::Identities::Admin.statuses[:active]
        )
      end

      test 'creates and returns a new other income when request is valid' do
        params = ActionController::Parameters.new(
          income_date: Time.current.to_date.to_s,
          source:      'Consulting',
          amount:      '150.00',
          description: 'Q3 Advisory Fee'
        )

        request = Finance::OtherIncomes::AdminsCreateRequest.new(params: params)

        assert_difference 'Finance::OtherIncome.count', 1 do
          other_income = AdminsCreateManager.execute(
            request:          request,
            identities_admin: @admin
          )

          assert_instance_of Finance::OtherIncome, other_income
          assert_equal Date.current, other_income.income_date
          assert_equal 'Consulting', other_income.source
          assert_equal 150.00, other_income.amount
          assert_equal 'Q3 Advisory Fee', other_income.description
          assert_equal @admin.id, other_income.admin_created_by_id
          assert_equal 'active', other_income.status
          assert_predicate other_income, :persisted?
        end
      end

      test 'raises Errors::ValidationError when request is invalid' do
        params = ActionController::Parameters.new(
          income_date: nil,
          source:      nil,
          amount:      '-10.00',
          description: nil
        )

        request = Finance::OtherIncomes::AdminsCreateRequest.new(params: params)

        assert_no_difference 'Finance::OtherIncome.count' do
          error = assert_raises(Errors::ValidationError) do
            AdminsCreateManager.execute(
              request:          request,
              identities_admin: @admin
            )
          end

          assert_equal 'There was an error when creating the other income', error.title
          assert error.messages.present?
        end
      end

      private

    end
  end
end
