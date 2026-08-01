require 'test_helper'

module Finance
  module OtherIncomes
    class AdminsUpdateManagerTest < ActiveSupport::TestCase

      setup do
        @finance_other_income = ::Finance::OtherIncome.create!(
          uuid:        SecureRandom.uuid,
          income_date: Time.current.to_date.to_s,
          source:      'Consulting',
          amount:      '150.00',
          description: 'Q3 Advisory Fee'
        )
      end

      test 'updates and returns the other income when request is valid' do
        params = ActionController::Parameters.new(
          id:          @finance_other_income.id,
          income_date: Time.current.to_date.to_s,
          source:      'Rent',
          amount:      '1500.00',
          description: 'Q3 Office Rent'
        )

        request      = Finance::OtherIncomes::AdminsUpdateRequest.new(params: params)
        other_income = AdminsUpdateManager.execute(request: request)

        assert_instance_of Finance::OtherIncome, other_income
        assert_equal @finance_other_income.id, other_income.id

        assert_equal 'Rent', other_income.source
        assert_equal 1500.00, other_income.amount.to_f
        assert_equal 'Q3 Office Rent', other_income.description
        assert_equal Date.current.to_s, other_income.income_date.to_s

        @finance_other_income.reload
        assert_equal 'Rent', @finance_other_income.source
        assert_equal 'Q3 Office Rent', @finance_other_income.description
      end

      test 'raises Errors::ValidationError when update request is invalid' do
        invalid_params = ActionController::Parameters.new(
          id:          @finance_other_income.id,
          income_date: nil,
          source:      nil,
          amount:      '-50',
          description: nil
        )

        request = Finance::OtherIncomes::AdminsUpdateRequest.new(params: invalid_params)

        error = assert_raises(Errors::ValidationError) do
          AdminsUpdateManager.execute(request: request)
        end

        assert_equal 'There was an error when updating the other income', error.title
        assert error.messages.present?
      end

    end
  end
end
