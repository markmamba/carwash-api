namespace :admins do
  get 'health', controller: '/admins/health', action: 'show'

  namespace :identities do
    namespace :admins do
      namespace :sessions do
        post   '',        controller: '/admins/identities/admins/sessions', action: 'create'
        delete '',        controller: '/admins/identities/admins/sessions', action: 'destroy'
        get    'current', controller: '/admins/identities/admins/sessions', action: 'current'
      end
    end
  end
end
