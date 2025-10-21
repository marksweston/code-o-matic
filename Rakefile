require "active_record"
require "sqlite3"

namespace :db do
  task :migrate do
    ActiveRecord::Base.establish_connection(
      adapter: "sqlite3",
      database: "code_o_matic_1337.sqlite3"
    )
    ActiveRecord::MigrationContext.new("db/migrate").migrate
  end
end
