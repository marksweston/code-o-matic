require "active_record"

ActiveRecord::Base.establish_connection(
  adapter:  "sqlite3",
  database: File.expand_path("../code_o_matic_1337.sqlite3", __dir__)
)
