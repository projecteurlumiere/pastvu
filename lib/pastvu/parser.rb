# frozen_string_literal: true

require "json"

module Pastvu
  module Parser
    class << self
      def to_json(hash)
        JSON.dump(hash)
      end

      def to_hash(json)
        JSON.parse(json)
      end
    end
  end
end
