require_relative "db/setup"
require "active_record"
require "yaml"

include ActiveRecord::Tasks

db_config = ActiveRecord::Base.connection_db_config.configuration_hash

DatabaseTasks.env = ENV['APP_ENV'] || 'development'
DatabaseTasks.root = File.dirname(__FILE__)
DatabaseTasks.db_dir = 'db'
DatabaseTasks.migrations_paths = [File.join('db', 'migrate')]
DatabaseTasks.database_configuration = { 'development' => db_config }

load 'active_record/railties/databases.rake'

task :environment do
  # Connection is already established by require_relative "db/setup"
end

