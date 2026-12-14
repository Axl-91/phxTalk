defmodule PhxTalk.Repo.Migrations.AddNicknameToUsers do
  use Ecto.Migration

  def change do
    alter table(:users) do
      add :nickname, :string, null: false
    end

    create unique_index(:users, [:nickname])
  end
end
