# typed: true

module Finance
  module OtherIncomes
    class AdminsUpdateManager

      extend T::Sig

      sig do
        params(
          request: Finance::OtherIncomes::AdminsUpdateRequest
        ).returns(
          Finance::OtherIncome
        )
      end
      def self.execute(request:)
        other_income = Finance::OtherIncome.find_by!(
          id:     request.id,
          status: Finance::OtherIncome.statuses[:active]
        )

        validator = AdminsUpdateValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when updating the other income',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        other_income.assign_attributes(
          income_date: request.income_date,
          source:      request.source,
          amount:      request.amount,
          description: request.description
        )

        ActiveRecord::Base.transaction do
          other_income.save!
        end

        return other_income
      end

    end
  end
end
