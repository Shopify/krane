# frozen_string_literal: true

require 'date'
require 'yaml'

module Krane
  # Loads YAML documents without deserializing arbitrary Ruby classes.
  # Uses Psych::ClassLoader::Restricted directly so it works on all Psych
  # versions supported by krane (Psych.safe_load_stream requires Psych 5.3+).
  module SafeYAML
    PERMITTED_CLASSES = %w(Symbol Date Time).freeze

    class << self
      def load_stream(yaml, filename: nil)
        if block_given?
          Psych.parse_stream(yaml, filename: filename) do |document|
            yield load_document(document)
          end
        else
          Psych.parse_stream(yaml, filename: filename).children.map { |document| load_document(document) }
        end
      end

      def load_document(document)
        class_loader = Psych::ClassLoader::Restricted.new(PERMITTED_CLASSES, [])
        scanner = Psych::ScalarScanner.new(class_loader)
        Psych::Visitors::ToRuby.new(scanner, class_loader).accept(document)
      end
    end
  end
end
