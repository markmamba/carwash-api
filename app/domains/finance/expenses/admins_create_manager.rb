# typed: true

module Finance
  module Expenses
    class AdminsCreateManager

      extend T::Sig

      sig do
        params(
          request:          AdminsCreateRequest,
          identities_admin: Identities::Admin
        ).returns(
          Finance::Expense
        )
      end
      def self.execute(request:, identities_admin:)
        validator = AdminsCreateValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when creating the expense',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        expense = Finance::Expense.new(
          uuid:                SecureRandom.uuid,
          expense_date:        request.expense_date,
          category:            request.category,
          amount:              request.amount,
          description:         request.description,
          admin_created_by_id: identities_admin.id,
          status:              Finance::Expense.statuses[:active]
        )

        ActiveRecord::Base.transaction do
          expense.save!
        end

        expense
      end

    end
  end
end
