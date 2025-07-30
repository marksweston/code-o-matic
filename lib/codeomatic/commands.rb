require 'code_o_matic'

module CodeOMatic
  module Commands
    Registry = CLI::Kit::CommandRegistry.new(default: 'help')

    def self.register(const, cmd, path)
      autoload(const, path)
      Registry.add(->() { const_get(const) }, cmd)
    end

    register :Example, 'example', 'codeomatic/commands/example'
    register :Help,    'help',    'codeomatic/commands/help'
  end
end
