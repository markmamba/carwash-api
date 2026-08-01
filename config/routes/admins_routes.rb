namespace :admins do
  get 'health', controller: '/admins/health', action: 'show'

  namespace :finance do
    namespace :daily_sales do
      post   '',     controller: '/admins/finance/daily_sales', action: 'create'
      get    '',     controller: '/admins/finance/daily_sales', action: 'index'
      get    ':id',  controller: '/admins/finance/daily_sales', action: 'show'
      patch  ':id',  controller: '/admins/finance/daily_sales', action: 'update'
      delete ':id',  controller: '/admins/finance/daily_sales', action: 'destroy'
    end

    namespace :daily_closings do
      post   '',     controller: '/admins/finance/daily_closings', action: 'create'
      get    '',     controller: '/admins/finance/daily_closings', action: 'index'
      get    ':id',  controller: '/admins/finance/daily_closings', action: 'show'
      patch  ':id',  controller: '/admins/finance/daily_closings', action: 'update'
    end

    namespace :expenses do
      post   '',     controller: '/admins/finance/expenses', action: 'create'
      get    '',     controller: '/admins/finance/expenses', action: 'index'
      get    ':id',  controller: '/admins/finance/expenses', action: 'show'
      patch  ':id',  controller: '/admins/finance/expenses', action: 'update'
      delete ':id',  controller: '/admins/finance/expenses', action: 'destroy'
    end

    namespace :bank_deposits do
      post   '',     controller: '/admins/finance/bank_deposits', action: 'create'
      get    '',     controller: '/admins/finance/bank_deposits', action: 'index'
      get    ':id',  controller: '/admins/finance/bank_deposits', action: 'show'
      patch  ':id',  controller: '/admins/finance/bank_deposits', action: 'update'
      delete ':id',  controller: '/admins/finance/bank_deposits', action: 'destroy'
    end

    namespace :other_incomes do
      post   '',     controller: '/admins/finance/other_incomes', action: 'create'
      get    '',     controller: '/admins/finance/other_incomes', action: 'index'
      get    ':id',  controller: '/admins/finance/other_incomes', action: 'show'
      patch  ':id',  controller: '/admins/finance/other_incomes', action: 'update'
      delete ':id',  controller: '/admins/finance/other_incomes', action: 'destroy'
    end

    namespace :loans do
      post   '',          controller: '/admins/finance/loans', action: 'create'
      get    '',          controller: '/admins/finance/loans', action: 'index'
      get    ':id',       controller: '/admins/finance/loans', action: 'show'
      patch  ':id/repay', controller: '/admins/finance/loans', action: 'repay'
      patch  ':id',       controller: '/admins/finance/loans', action: 'update'
      delete ':id',       controller: '/admins/finance/loans', action: 'destroy'
    end
  end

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
