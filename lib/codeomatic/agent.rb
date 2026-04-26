# frozen_string_literal: true

class Agent
  def self.base_toolset = [
    Tools::ReadFile,
    Tools::ListFiles,
    Tools::EditFile,
    Tools::RunShellCommand,
    Tools::QueryUser,
  ].freeze

  def initialize
    @chat = Chat.create!
    initialize_chat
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

  def initialize_chat()
    @chat.with_tools(*current_toolset)
    @chat.with_instructions(build_instructions)
  end

  def current_toolset
    Agent.base_toolset + [
      Tools::Workbench.new(chat: @chat),
      Tools::WorkbenchState.new(chat: @chat)
    ]
  end

  def build_instructions
    parts = [Prompts::PersonaAndRole.text]
    agent_config = Prompts::AgentConfig.load
    parts << agent_config if agent_config
    parts.join("\n\n")
  end

  def handle_command(user_input)
    command, argument = user_input.split(" ", 2)
    case command.downcase
    when "/exit"
      exit_command
    when "/resume"
      resume_command(argument)
    when "/reload"
      reload_command
    else
      puts "Unknown command: #{command}"
    end
  end

  def reload_command
    @chat.with_instructions(build_instructions)
    puts "Reloaded AGENTS.md configuration."
    if Prompts::AgentConfig.exists?
      Prompts::AgentConfig::PATHS.each do |path_fn|
        path = path_fn.call
        puts "  - #{path}" if File.exist?(path)
      end
    else
      puts "  (no AGENTS.md files found)"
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
        initialize_chat
        puts "Resumed chat ##{chat_id}"
      else
        puts "Chat with ID #{chat_id} not found."
      end
    end
  end
end
