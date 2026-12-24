# frozen_string_literal: true

module Pastvu
  class Model
    def initialize(attributes)
      @attributes = attributes
    end

    def method_missing(name, *args)
      name = name.to_s

      if name.end_with?("=")
        @attributes[snakecase(name)] = args.first
      elsif (pair = @attributes.find { |k, _| snakecase(k) == name.delete_suffix("=") })
        pair[1]
      else
        super(name.to_sym, *args)
      end
    end

    def respond_to_missing?(name, include_private = false)
      key = name.to_s.delete_suffix("=")

      @attributes.any? { |k, _| snakecase(k) == key } || super
    end

    def to_h
      @attributes.each_with_object({}) do |(key, value), hash|
        hash[camelize(snakecase(key)).to_sym] = value
      end
    end

    alias_method :to_hash, :to_h

    def to_json
      Parser.to_json(to_hash)
    end

    private

    def snakecase(camel_cased_word)
      camel_cased_word.to_s.gsub(/::/, "/").
        gsub(/([A-Z]+)([A-Z][a-z])/,'\1_\2').
        gsub(/([a-z\d])([A-Z])/,'\1_\2').
        tr("-", "_").
        downcase
    end

    def camelize(snake_cased_word, capitalize_first_letter = false)
      array = snake_cased_word.to_s.split("_").collect(&:capitalize)
      array[0]&.downcase! unless capitalize_first_letter
      array.join
    end
  end
end
