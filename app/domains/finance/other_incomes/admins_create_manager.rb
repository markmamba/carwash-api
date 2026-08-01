# typed: true

module Finance
  module OtherIncomes
    class AdminsCreateManager

      extend T::Sig

      sig do
        params(
          request:          Finance::OtherIncomes::AdminsCreateRequest,
          identities_admin: Identities::Admin
        ).returns(
          Finance::OtherIncome
        )
      end
      def self.execute(request:, identities_admin:)
        validator = AdminsCreateValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when creating the other income',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        other_income = Finance::OtherIncome.new(
          uuid:                SecureRandom.uuid,
          income_date:         request.income_date,
          source:              request.source,
          amount:              request.amount,
          description:         request.description,
          admin_created_by_id: identities_admin.id,
          status:              Finance::OtherIncome.statuses[:active]
        )

        ActiveRecord::Base.transaction do
          other_income.save!
        end

        other_income
      end

    end
  end
end
