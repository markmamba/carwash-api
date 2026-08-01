require 'test_helper'

module Finance
  module OtherIncomes
    class AdminsIndexManagerTest < ActiveSupport::TestCase

      setup do
        @finance_other_income = ::Finance::OtherIncome.create!(
          uuid:        SecureRandom.uuid,
          income_date: Time.current.to_date.to_s,
          source:      'Consulting',
          amount:      '150.00',
          description: 'Q3 Advisory Fee'
        )
      end

      test 'returns other incomes when request is valid' do
        params = ActionController::Parameters.new(
          income_date: Time.current.to_date.to_s,
          order_by:    'income_date',
          order_dir:   'desc'
        )

        request       = Finance::OtherIncomes::AdminsIndexRequest.new(params: params)
        other_incomes = AdminsIndexManager.execute(request: request)

        assert_kind_of ActiveRecord::Relation, other_incomes
        assert_equal 1, other_incomes.count
        assert_equal @finance_other_income.id, other_incomes.first.id
        assert_equal @finance_other_income.income_date, other_incomes.first.income_date
        assert_equal @finance_other_income.source, other_incomes.first.source
        assert_equal @finance_other_income.amount, other_incomes.first.amount
      end

      test 'raises Errors::ValidationError when request is invalid' do
        params = ActionController::Parameters.new(
          order_by:  'income_date',
          order_dir: 'invalid_direction'
        )

        request = Finance::OtherIncomes::AdminsIndexRequest.new(params: params)

        error = assert_raises(Errors::ValidationError) do
          AdminsIndexManager.execute(request: request)
        end

        assert_equal 'There was an error when fetching other incomes', error.title
        assert error.messages.present?
      end

    end
  end
end
