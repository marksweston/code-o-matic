require 'cli/ui'
require 'cli/kit'

CLI::UI::StdoutRouter.enable

module CodeOMatic
  TOOL_NAME = 'codeomatic'
  ROOT      = File.expand_path('../..', __FILE__)
  LOG_FILE  = '/tmp/codeomatic.log'

  autoload(:EntryPoint, 'codeomatic/entry_point')
  autoload(:Commands,   'codeomatic/commands')

  Config = CLI::Kit::Config.new(tool_name: TOOL_NAME)
  Command = CLI::Kit::BaseCommand

  Executor = CLI::Kit::Executor.new(log_file: LOG_FILE)
  Resolver = CLI::Kit::Resolver.new(
    tool_name: TOOL_NAME,
    command_registry: CodeOMatic::Commands::Registry
  )

  ErrorHandler = CLI::Kit::ErrorHandler.new(log_file: LOG_FILE)
end
