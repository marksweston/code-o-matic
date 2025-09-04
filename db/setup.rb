# requiring these in the main launch script is a bad idea because sometimes (e.g. running migrations)
# we want to run db/setup by itself.
require "active_record"
require "logger"

ActiveRecord::Base.logger = Logger.new(File.expand_path("../logs/active_record.log", __dir__))
ActiveRecord::Base.establish_connection(
  adapter:  "sqlite3",
  database: File.expand_path("../code_o_matic_1337.sqlite3", __dir__)
)
