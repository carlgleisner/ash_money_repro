defmodule AshMoneyRepro.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [AshMoneyRepro.Repo]

    opts = [strategy: :one_for_one, name: AshMoneyRepro.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
