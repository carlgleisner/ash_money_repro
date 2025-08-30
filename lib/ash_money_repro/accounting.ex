defmodule AshMoneyRepro.Accounting do
  use Ash.Domain,
    otp_app: :ash_money_repro

  resources do
    resource AshMoneyRepro.Accounting.Transaction do
      define :create_transaction, action: :create
    end

    resource AshMoneyRepro.Accounting.Account do
      define :create_account, action: :create
      define :read_accounts, action: :read
      define :get_account_by_name, action: :get_by_name, args: [:name]
    end
  end
end
