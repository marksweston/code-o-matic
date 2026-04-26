# frozen_string_literal: true

require "base64"
require "json"

module Codeomatic
  module Workbench
    module ArtifactStore
      module_function

      def dump(value)
        { "format" => "json", "value" => JSON.parse(JSON.generate(value)) }
      rescue JSON::GeneratorError, TypeError
        begin
          { "format" => "marshal", "value" => Base64.strict_encode64(Marshal.dump(value)) }
        rescue TypeError
          { "format" => "inspect", "value" => value.inspect }
        end
      end

      def load(entry)
        return nil if entry.nil?

        case fetch(entry, "format")
        when "json"
          fetch(entry, "value")
        when "marshal"
          Marshal.load(Base64.decode64(fetch(entry, "value"))) # rubocop:disable Security/MarshalLoad
        else
          fetch(entry, "value")
        end
      end

      def load_all(entries)
        (entries || {}).to_h do |name, entry|
          [name.to_s, load(entry)]
        end
      end

      def names(entries)
        (entries || {}).keys.map(&:to_s)
      end

      def fetch(entries, key)
        entries[key] || entries[key.to_sym]
      end
      private_class_method :fetch
    end
  end
end
