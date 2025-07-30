require 'code_o_matic'

module CodeOMatic
  module Commands
    class Example < CodeOMatic::Command
      def call(_args, _name)
        puts 'neato'

        if rand < 0.05
          raise(CLI::Kit::Abort, "you got unlucky!")
        end
      end

      def self.help
        "A dummy command.\nUsage: {{command:#{CodeOMatic::TOOL_NAME} example}}"
      end
    end
  end
end
