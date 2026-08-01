require 'test_helper'

module Finance
  module OtherIncomes
    class AdminsUpdateValidatorTest < ActiveSupport::TestCase

      setup do
        @finance_other_income = ::Finance::OtherIncome.create!(
          uuid:        SecureRandom.uuid,
          income_date: Time.current.to_date.to_s,
          source:      'Consulting',
          amount:      '150.00',
          description: 'Q3 Advisory Fee'
        )
      end

      test 'validates income_date' do
        params = ActionController::Parameters.new(
          id:          @finance_other_income.id,
          income_date: nil,
          source:      'Consulting',
          amount:      '150.00',
          description: 'Q3 Advisory Fee'
        )

        request   = Finance::OtherIncomes::AdminsUpdateRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsUpdateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:income_date].present?
        assert_includes validator.errors.messages[:income_date], 'Income date is required'
      end

      test 'validates source' do
        params = ActionController::Parameters.new(
          id:          @finance_other_income.id,
          income_date: Time.current.to_date.to_s,
          source:      nil,
          amount:      '150.00',
          description: 'Q3 Advisory Fee'
        )

        request   = Finance::OtherIncomes::AdminsUpdateRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsUpdateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:source].present?
        assert_includes validator.errors.messages[:source], 'Source is required'
      end

      test 'validates amount' do
        params = ActionController::Parameters.new(
          id:          @finance_other_income.id,
          income_date: Time.current.to_date.to_s,
          source:      'Consulting',
          amount:      nil,
          description: 'Q3 Advisory Fee'
        )

        request   = Finance::OtherIncomes::AdminsUpdateRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsUpdateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:amount].present?
        assert_includes validator.errors.messages[:amount], 'Amount is required'
      end

      test 'validates amount is greater than zero' do
        params = ActionController::Parameters.new(
          id:          @finance_other_income.id,
          income_date: Time.current.to_date.to_s,
          source:      'Consulting',
          amount:      '-50',
          description: 'Q3 Advisory Fee'
        )

        request   = Finance::OtherIncomes::AdminsUpdateRequest.new(params: params)
        validator = Finance::OtherIncomes::AdminsUpdateValidator.new(request: request)

        assert_not validator.valid?
        assert validator.errors[:amount].present?
        assert_includes validator.errors.messages[:amount], 'Amount must be greater than zero'
      end

    end
  end
end
