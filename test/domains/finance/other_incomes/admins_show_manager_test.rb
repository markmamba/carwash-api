require 'test_helper'

module Finance
  module OtherIncomes
    class AdminsShowManagerTest < ActiveSupport::TestCase

      setup do
        @finance_other_income = ::Finance::OtherIncome.create!(
          uuid:        SecureRandom.uuid,
          income_date: Time.current.to_date.to_s,
          source:      'Consulting',
          amount:      '150.00',
          description: 'Q3 Advisory Fee'
        )
      end

      test 'returns other income when request is valid' do
        params = ActionController::Parameters.new(
          id: @finance_other_income.id
        )

        request      = Finance::OtherIncomes::AdminsShowRequest.new(params: params)
        other_income = AdminsShowManager.execute(request: request)

        assert_instance_of Finance::OtherIncome, other_income
        assert_equal @finance_other_income.id, other_income.id
        assert_equal @finance_other_income.income_date, other_income.income_date
        assert_equal @finance_other_income.source, other_income.source
        assert_equal @finance_other_income.amount, other_income.amount
      end

      test 'raises ActiveRecord::RecordNotFound when other income is not found' do
        params = ActionController::Parameters.new(
          id: 999999
        )

        request = Finance::OtherIncomes::AdminsShowRequest.new(params: params)

        assert_raises(ActiveRecord::RecordNotFound) do
          AdminsShowManager.execute(request: request)
        end
      end

    end
  end
end
