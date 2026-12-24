# frozen_string_literal: true

module Pastvu
  class Photo < Model
    # VALID_ATTRIBUTES = %w[cid s file title dir geo year ccount]
    # attr_accessor *VALID_ATTRIBUTES

    def reload
      Pastvu.photo @attributes["cid"]
    end

    def comments
      Pastvu.comments @attributes["cid"]
    end

    def download(size, path)
      raise ArgumentError, "expect size to be correct symbol" unless %i[original standard thumbnail thumb].include?(size)
      raise ArgumentError, "expect file extension to be .jpeg or .jpg" unless path[-4..-1] == ".jpg" || path[-5..-1] == ".jpeg"

      Request.download(method(size).call, path)
    end

    def standard
      "https://img.pastvu.com/d/#{file}"
    end

    def original
      "https://img.pastvu.com/a/#{file}"
    end

    def thumbnail
      "https://img.pastvu.com/h/#{file}"
    end

    def thumb
      thumbnail
    end
  end
end
