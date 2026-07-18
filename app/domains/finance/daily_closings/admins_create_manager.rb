# typed: true

module Finance
  module DailyClosings
    class AdminsCreateManager

      extend T::Sig

      sig do
        params(
          request:          AdminsCreateRequest,
          identities_admin: Identities::Admin
        ).returns(
          Finance::DailyClosing
        )
      end
      def self.execute(request:, identities_admin:)
        validator = AdminsCreateValidator.new(request: request)

        unless validator.valid?
          raise Errors::ValidationError.new(
            title:    'There was an error when creating the daily closing',
            messages: validator.errors.messages,
            request:  JSON.parse(request.to_json(), symbolize_names: true)
          )
        end

        daily_closing = Finance::DailyClosing.new(
          uuid:                SecureRandom.uuid,
          closing_date:          request.closing_date,
          lunch_deduction:       request.lunch_deduction.presence || 0,
          notes:                 request.notes,
          admin_created_by_id:   identities_admin.id
        )

        ActiveRecord::Base.transaction do
          daily_closing.save!
        end

        daily_closing
      end

    end
  end
end
