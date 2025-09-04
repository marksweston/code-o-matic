# frozen_string_literal: true

class Agent
  def self.current_toolset = [
    Tools::ReadFile,
    Tools::ListFiles,
    Tools::EditFile,
    Tools::RunShellCommand,
  ]

  def initialize
    @chat = Chat.create!
    @chat.with_tools(*Agent.current_toolset)
  end

  def run
    puts "Chat with the agent. Type 'exit' to ... well, exit"
    loop do
      print "> "
      user_input = gets.chomp
      break if user_input == "exit"

      response = @chat.ask user_input
      puts response.content
    end
  end
end
