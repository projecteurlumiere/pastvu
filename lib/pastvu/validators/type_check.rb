# frozen_string_literal: true

module Pastvu
  module TypeCheck
    ALLOWED_TYPES = {
      cid:        Integer,
      distance:   Integer, # <= 1000000 (meters)
      except:     Integer,
      geo:        Array, # [lat and lon]
      geometry:   Hash, # [geoJSON]
      isPainting: [TrueClass, FalseClass],
      limit:      Integer, # <= 30
      localWork:  [TrueClass, FalseClass],
      showDel:    [TrueClass, FalseClass],
      skip:       Integer, # <= 999
      startAt:    Integer,
      type:       String, # comments: "photo" or "news"
      year:       Integer,
      year2:      Integer,
      z:          Integer
    }.freeze

    # overrides
    METHODS = {
      nearest_photos: { type: Integer } # photo: 1, painting: 2
    }.to_h { |k, v| [k, ALLOWED_TYPES.merge(v).freeze] }
     .freeze

    class << self
      def validate(params, method = nil)
        types = METHODS[method] || ALLOWED_TYPES

        errors = {}
        types.each do |k, type|
          param = params[k]
          next if param.nil?
          next if correct_type? param, type

          errors.merge!({ k.to_sym => [param, type] })
        end

        errors.empty? ? true : report_errors(errors)
      end

      def report_errors(errors)
        report = errors.map do |k, v|
          "\n#{k}: #{v[0]} must be #{v[1]}"
        end.join(", ")

        raise ArgumentError, "expect correct params type\n #{report}"
      end

      def correct_type?(param, type)
        if type.instance_of?(Array)
          type.any? { |type| param.instance_of?(type) }
        else
          param.instance_of?(type)
        end
      end
    end
  end
end
