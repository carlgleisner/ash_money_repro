# AshMoney aggregate sum filtering by currency code

When using AshMoney, filtering by `currency_code` in an aggregate using AshMoney raises an exception.

## To run this reproduction

```sh
mix deps.get
mix setup # or: mix reset
iex -S mix
```

This migrates, seeds and brings aliases.

Then try loading the sum of the account named `"USD"`:

```elixir
Accounting.get_account_by_name!("USD") |> Ash.load!([:sum_of_usd_transactions])
```

If you comment out the filter in the aggregate it works.

## Description

The [documentation gives](https://hexdocs.pm/ash_money/getting-started-with-ash-money.html#ashpostgres-support)
an example of summing amounts while filtering by currency code (summing mixed currencies must be done in the application layer):

```elixir
sum :sum_of_usd_balances, :accounts, :balance do
  filter expr(balance[:currency_code] == "USD")
end
```

This reproduction has a resource `Transaction` that `belongs_to` an `Account`. The `Account` resource has an aggregation that sums up all `USD` by filtering out other currencies than `USD`, i.e. like the one in the documentation.

```elixir
sum :sum_of_usd_transactions, :transactions, :amount do
  # Comment out to sum at all
  filter expr(amount[:currency_code] == "USD")
end
```

While the aggregate works for summing up the amounts of transactions of the same currency, adding the filter as in the docs raises an exception:

```elixir
usd_account = Accounting.get_account_by_name!("USD") |> Ash.load!([:sum_of_usd_transactions])

** (Ash.Error.Unknown) 
Bread Crumbs:
  > Exception raised in: AshMoneyRepro.Accounting.Account.read

Unknown Error

* ** (FunctionClauseError) no function clause matching in anonymous fn/1 in AshSql.Expr.split_at_paths/4
  (ash_sql 0.2.90) lib/expr.ex:2830: anonymous fn({:currency, :currency_code, :string, []}) in AshSql.Expr.split_at_paths/4
  (elixir 1.18.4) lib/enum.ex:4404: Enum.find_list/3
  (ash_sql 0.2.90) lib/expr.ex:2835: AshSql.Expr.split_at_paths/4
  (ash_sql 0.2.90) lib/expr.ex:504: AshSql.Expr.default_dynamic_expr/6
  (ash_sql 0.2.90) lib/expr.ex:1210: AshSql.Expr.default_dynamic_expr/6
  (ash_sql 0.2.90) lib/filter.ex:38: anonymous fn/2 in AshSql.Filter.add_filter_expression/2
  (elixir 1.18.4) lib/enum.ex:2546: Enum."-reduce/3-lists^foldl/2-0-"/3
  (ash_sql 0.2.90) lib/filter.ex:22: AshSql.Filter.filter/4
    (ash_sql 0.2.90) lib/expr.ex:2830: anonymous fn({:currency, :currency_code, :string, []}) in AshSql.Expr.split_at_paths/4
    (elixir 1.18.4) lib/enum.ex:4404: Enum.find_list/3
    (ash_sql 0.2.90) lib/expr.ex:2835: AshSql.Expr.split_at_paths/4
    (ash_sql 0.2.90) lib/expr.ex:504: AshSql.Expr.default_dynamic_expr/6
    (ash_sql 0.2.90) lib/expr.ex:1210: AshSql.Expr.default_dynamic_expr/6
    (ash_sql 0.2.90) lib/filter.ex:38: anonymous fn/2 in AshSql.Filter.add_filter_expression/2
    (elixir 1.18.4) lib/enum.ex:2546: Enum."-reduce/3-lists^foldl/2-0-"/3
    iex:2: (file)
```

If one comments out the filter in the aggregate the amounts are summed up:

```elixir
aggregates do
  sum :sum_of_usd_transactions, :transactions, :amount do
    # Comment out to sum at all
    # filter expr(amount[:currency_code] == "USD")
  end
end
```

```elixir
usd_account = Accounting.get_account_by_name!("USD") |> Ash.load!([:sum_of_usd_transactions])
%AshMoneyRepro.Accounting.Account{
  id: "c59a53eb-0a8d-4195-b3f2-14652f3806fc",
  name: "USD",
  sum_of_usd_transactions: Money.new(:USD, "70"),
  transactions: #Ash.NotLoaded<:relationship, field: :transactions>,
  __meta__: #Ecto.Schema.Metadata<:loaded, "accounts">
}
```

Obviously, it won't work with an account that has transactions in more than one currency.
