# typed: true

module Finance
  module OtherIncomes
    class AdminsShowManager

      extend T::Sig

      sig do
        params(
          request: Finance::OtherIncomes::AdminsShowRequest
        ).returns(
          Finance::OtherIncome
        )
      end
      def self.execute(request:)
        id = request.id

        if id.nil?
          raise Errors::ValidationError.new(
            message: 'OtherIncomeID is required'
          )
        end

        other_income = Finance::OtherIncome
          .includes(:admin_created_by)
          .find_by!(id: id)

        return other_income
      end

    end
  end
end
