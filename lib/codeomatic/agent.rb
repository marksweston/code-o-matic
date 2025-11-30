# frozen_string_literal: true

class Agent
  def self.current_toolset = [
    Tools::ReadFile,
    Tools::ListFiles,
    Tools::EditFile,
    Tools::RunShellCommand,
    Tools::QueryUser,
  ]

  def initialize
    @chat = Chat.create!
    initialize_chat(@chat)
  end

  def run
    puts "Chat with the agent. Type /exit to ... well, exit"
    puts "Type /resume <chat_id> to resume a previous chat."
    loop do
      user_input = Readline.readline("> ", true)
      if user_input.start_with?("/")
        command_result = handle_command(user_input)
        break if command_result == :exit
      else
        handle_chat(user_input)
      end
    end
  end

  private

  def initialize_chat(chat)
    @chat.with_tools(*Agent.current_toolset)
    @chat.with_instructions(Prompts::PersonaAndRole.text)
  end

  def handle_command(user_input)
    command, argument = user_input.split(" ", 2)
    case command.downcase
    when "/exit"
      exit_command
    when "/resume"
      resume_command(argument)
    else
      puts "Unknown command: #{command}"
    end
  end

  def handle_chat(user_input)
    response = @chat.ask user_input
    puts response.content
  end

  def exit_command
    puts "Chat ID: #{@chat.id}"
    return :exit
  end

  def resume_command(arg)
    if arg.nil?
      puts "Usage: /resume <chat_id>"
    else
      chat_id = arg.to_i
      resumable_chat = Chat.find_by(id: chat_id)
      if resumable_chat
        @chat = resumable_chat
        initialize_chat(@chat)
        puts "Resumed chat ##{chat_id}"
      else
        puts "Chat with ID #{chat_id} not found."
      end
    end
  end
end
