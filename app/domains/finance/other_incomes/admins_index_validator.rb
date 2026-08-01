# typed: true

module Finance
  module OtherIncomes
    class AdminsIndexValidator < BaseIndexValidator

      extend T::Sig

      sig { returns(T.nilable(String)) }
      attr_reader :income_date

      validate :income_date_valid?

      sig { params(request: Finance::OtherIncomes::AdminsIndexRequest).void }
      def initialize(request:)
        super(request: request)
        @income_date = request.income_date
      end

      private

        sig { returns(T::Array[String]) }
        def valid_order_columns
          [
            'id',
            'income_date',
            'source',
            'amount',
            'created_at',
            'updated_at'
          ]
        end

        sig { void }
        def income_date_valid?
          return if income_date.blank?

          match = income_date.to_s.match(/\A(\d{4})-(\d{2})-(\d{2})\z/)

          unless match
            errors.add(:income_date, 'Income date must be in YYYY-MM-DD format')
            return
          end

          year, month, day = match.captures.map(&:to_i)
          unless Date.valid_date?(year, month, day)
            errors.add(:income_date, 'Income date must be a real calendar date')
          end
        end

    end
  end
end
