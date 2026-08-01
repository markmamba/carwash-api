require 'test_helper'

module Finance
  module OtherIncomes
    class AdminsDestroyManagerTest < ActiveSupport::TestCase

      setup do
        @finance_other_income = ::Finance::OtherIncome.create!(
          uuid:        SecureRandom.uuid,
          income_date: Time.current.to_date.to_s,
          source:      'Consulting',
          amount:      '150.00',
          description: 'Q3 Advisory Fee'
        )
      end

      test 'destroys other income when request is valid' do
        params = ActionController::Parameters.new(
          id: @finance_other_income.id
        )

        request = Finance::OtherIncomes::AdminsDestroyRequest.new(params: params)
        AdminsDestroyManager.execute(request: request)

        @finance_other_income.reload
        assert_equal Finance::OtherIncome.statuses[:archived], @finance_other_income.status

        assert_raises(ActiveRecord::RecordNotFound) do
          Finance::OtherIncome.find_by!(
            id:     @finance_other_income.id,
            status: Finance::OtherIncome.statuses[:active]
          )
        end
      end

      test 'raises ActiveRecord::RecordNotFound when other income is not found' do
        params = ActionController::Parameters.new(
          id: 999999
        )

        request = Finance::OtherIncomes::AdminsDestroyRequest.new(params: params)

        assert_raises ActiveRecord::RecordNotFound do
          AdminsDestroyManager.execute(request: request)
        end
      end

      test 'raises ActiveRecord::RecordNotFound when other income is already archived' do
        @finance_other_income.update!(status: Finance::OtherIncome.statuses[:archived])

        params  = ActionController::Parameters.new(id: @finance_other_income.id)
        request = Finance::OtherIncomes::AdminsDestroyRequest.new(params: params)

        assert_raises(ActiveRecord::RecordNotFound) do
          AdminsDestroyManager.execute(request: request)
        end
      end

    end
  end
end
