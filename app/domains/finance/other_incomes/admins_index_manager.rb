# typed: true

module Finance
  module OtherIncomes
    class AdminsIndexManager

      extend T::Sig

      sig do
        params(
          request: Finance::OtherIncomes::AdminsIndexRequest
        ).returns(ActiveRecord::Relation)
      end
      def self.execute(request:)
        validator = AdminsIndexValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when fetching other incomes',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        other_incomes = Finance::OtherIncome
          .where(status: Finance::OtherIncome.statuses[:active])

        if request.income_date.present?
          other_incomes = other_incomes.where(income_date: request.income_date)
        end

        if request.order_by.present?
          other_incomes = other_incomes.order(
            validator.order_by.to_sym => validator.order_dir.to_sym
          )
        end

        return other_incomes
      end

    end
  end
end
