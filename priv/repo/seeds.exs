alias AshMoneyRepro.Accounting

usd_account = Accounting.create_account!(%{name: "USD"})
mixed_account = Accounting.create_account!(%{name: "MIX"})

usd_transactions_params = [
  %{
    account_id: usd_account.id,
    amount: "11 USD"
  },
  %{
    account_id: usd_account.id,
    amount: "42 USD"
  },
  %{
    account_id: usd_account.id,
    amount: "17 USD"
  },
]

mixed_transactions_params = [
  %{
    account_id: mixed_account.id,
    amount: "11 USD"
  },
  %{
    account_id: mixed_account.id,
    amount: "42 SEK"
  },
  %{
    account_id: mixed_account.id,
    amount: "9 EUR"
  },
]

Accounting.create_transaction!(usd_transactions_params)
Accounting.create_transaction!(mixed_transactions_params)
