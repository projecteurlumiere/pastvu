# frozen_string_literal: true

module Pastvu
  class BasicResponse
    attr_accessor :hash
    attr_reader :json

    def initialize(response_body)
      @json = response_body
      if Pastvu.config.ensure_successful_responses
        @hash = self.to_hash
        raise RuntimeError, "Unexpected response from the server: #{@hash}"  unless @hash["result"]
      end
    end

    def json=(json)
      @json = json
      @hash = nil
    end

    def to_json
      @hash ? Parser.to_json(@hash) : @json
    end

    def to_h
      @hash || Parser.to_hash(@json)
    end

    alias_method :to_hash, :to_h
  end
end
