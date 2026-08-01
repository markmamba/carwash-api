# typed: true

module Finance
  module Loans
    class AdminsIndexManager

      extend T::Sig

      sig do
        params(
          request: Finance::Loans::AdminsIndexRequest
        ).returns(ActiveRecord::Relation)
      end
      def self.execute(request:)
        validator = AdminsIndexValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when fetching loans',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        loans = Finance::Loan
          .where.not(status: Finance::Loan.statuses[:archived])

        if request.lent_on.present?
          loans = loans.where(lent_on: request.lent_on)
        end

        if request.status.present?
          loans = loans.where(status: request.status)
        end

        if request.order_by.present?
          loans = loans.order(
            validator.order_by.to_sym => validator.order_dir.to_sym
          )
        end

        return loans
      end

    end
  end
end
