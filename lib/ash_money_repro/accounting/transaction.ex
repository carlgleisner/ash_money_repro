defmodule AshMoneyRepro.Accounting.Transaction do
  use Ash.Resource,
    otp_app: :ash_money_repro,
    domain: AshMoneyRepro.Accounting,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "transactions"
    repo AshMoneyRepro.Repo
  end

  actions do
    defaults [:read, :destroy]

    create :create do
      primary? true

      accept [:amount]

      argument :account_id, :uuid do
        allow_nil? false
        public? true
      end

      change manage_relationship(:account_id, :account, type: :append_and_remove)
    end
  end

  attributes do
    uuid_v7_primary_key :id

    attribute :amount, :money do
      allow_nil? false
      public? true
    end
  end

  relationships do
    belongs_to :account, AshMoneyRepro.Accounting.Account do
      allow_nil? false
      public? true
    end
  end
end
