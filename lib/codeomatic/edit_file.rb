# frozen_string_literal: true

module Tools
  class EditFile < RubyLLM::Tool
    description <<~DESCRIPTION
      Replaces the first occurrence of a string in a text file with a new string.

      Use this tool to make specific, targeted changes to a file. If the file does not exist, it will be created.

      Important: This tool only replaces the *first* instance of the string you provide in `old_str`. If you need to replace multiple instances, you will need to call this tool multiple times.
    DESCRIPTION
    param :path, desc: "The path to the file"
    param :old_str, desc: "Text to search for - must match exactly and must only have one match exactly"
    param :new_str, desc: "Text to replace old_str with"

    def execute(path:, old_str:, new_str:)
      content = File.exist?(path) ? File.read(path) : ""
      File.write(path, content.sub(old_str, new_str))
      "File updated successfully"
    rescue => e
      "Error: #{e.message}"
    end
  end
end
