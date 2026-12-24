# frozen_string_literal: true

require "net/http"
require "open-uri"

module Pastvu
  class Request
    class Error < StandardError; end

    attr_reader :response

    def initialize(method, params)
      @method = method
      @params = params

      request(build_uri)
    end

    def self.download(uri, path)
      download = URI.parse(uri).open("User-Agent" => Pastvu.config.user_agent)
      IO.copy_stream(download, path)
      File.new(path)
    end

    def request(uri)
      Net::HTTP.get_response(uri, "User-Agent" => Pastvu.config.user_agent) do |response|
        @response = response.body

        if response.code.to_i != 200 && Pastvu.config.ensure_successful_responses
          msg = <<~TXT
            Unexpected response from the server: #{response.code}
              method: #{query_from(uri)["method"]}
              params: #{query_from(uri)["params"]}
              path:   #{uri.host}#{uri.path}
          TXT

          raise Error, msg
        end
      end
    end

    private

    def query_from(uri)
      URI.decode_www_form(uri.query || "").to_h
    end

    def build_uri
      query = {
        method: @method,
        params: JSON.dump(@params)
      }

      URI::HTTPS.build(host: Pastvu.config.host,
                       path: Pastvu.config.path,
                       query: URI.encode_www_form(query))
    end
  end
end
