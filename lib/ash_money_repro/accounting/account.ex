defmodule AshMoneyRepro.Accounting.Account do
  use Ash.Resource,
    otp_app: :ash_money_repro,
    domain: AshMoneyRepro.Accounting,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "accounts"
    repo AshMoneyRepro.Repo
  end

  actions do
    defaults [
      :read,
      :destroy,
      create: [:name],
      update: [:name]
    ]

    read :get_by_name do
      get_by :name
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :name, :string do
      allow_nil? false
      public? true
    end
  end

  relationships do
    has_many :transactions, AshMoneyRepro.Accounting.Transaction do
      destination_attribute :account_id
    end
  end

  aggregates do
    sum :sum_of_usd_transactions, :transactions, :amount do
      # Comment out to sum at all
      filter expr(amount[:currency_code] == "USD")
    end
  end

  identities do
    identity :name, [:name]
  end
end
