# frozen_string_literal: true

module Pastvu
  module ValueCheck
    VALIDATIONS = {
      cid:      ->(c) { c >= 1 },
      distance: ->(d) { d.between?(1, 1_000_000) },
      geo:      [->(g) { g.size == 2 },
                ->(g) { g.all? { |coordinate| coordinate.instance_of?(Float) || coordinate.instance_of?(Integer) } }],
      geometry: ->(g) do
                  begin
                    permitted_types  = %w[Polygon MultiPolygon]
                    permitted_types.any? { |t| t == g["type"] }
                  rescue TypeError
                    false
                  end
                end,
      limit:    ->(l) { l.between?(1, 30) },
      skip:     ->(s) { s.between?(0, 999) },
      type:     ->(t) { %w[photo news].any?(t.downcase) },
      year:     ->(y, params) { y.between?(-100, 2000) && !params[:year2].nil? && y <= params[:year2] },
      year2:    ->(y, params) { y.between?(-100, 2000) && !params[:year].nil? && y >= params[:year] },
      z:        ->(z) { z >= 1 }
    }.freeze

    # overrides
    METHODS = {
      nearest_photos: {
        type:  ->(t) { [1, 2].include?(t) }, # photo: 1, painting: 2
        year:  ->(y, params) { y.between?(-100, 2000) && (params[:year2].nil? || y <= params[:year2]) },
        year2: ->(y, params) { y.between?(-100, 2000) && (params[:year].nil? || y >= params[:year]) }
      }
    }.to_h { |k, v| [k, VALIDATIONS.merge(v).freeze] }
     .freeze

    class << self
      def validate(params, method = nil)
        validations = METHODS[method] || VALIDATIONS

        errors = {}

        validations.each do |k, v|
          next if params[k].nil?

          value = params[k]

          passes = if v.instance_of?(Array)
                     call_each(v, value)
                   else
                     case v.arity
                     when 1
                       v.call(value)
                     else
                       v.call(value, params)
                     end
                   end

          next if passes

          errors.merge!({ k.to_sym => [value, v] })
        end

        if errors.empty?
          true
        else
          report_errors(errors)
        end
      end

      def report_errors(errors)
        report = errors.map do |k, v|
          reason = v[1].instance_of?(String) ? " (#{v[1]})" : ""

          "\n#{k}: #{v[0]}#{reason}"
        end.join(", ")

        raise ArgumentError, "expect params to pass validations\n #{report}"
      end

      def call_each(array, argument)
        array.each do |lambda|
          return false unless lambda.call(argument)
        end

        true
      end
    end
  end
end
