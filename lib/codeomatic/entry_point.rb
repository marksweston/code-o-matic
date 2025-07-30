require 'code_o_matic'

module CodeOMatic
  module EntryPoint
    def self.call(args)
      cmd, command_name, args = CodeOMatic::Resolver.call(args)
      CodeOMatic::Executor.call(cmd, command_name, args)
    end
  end
end
