# frozen_string_literal: true

module Pastvu
  module ParamsValidator
    class << self
      def validate!(params)
        TypeCheck.validate(params) if Pastvu.config.check_params_type
        ValueCheck.validate(params) if Pastvu.config.check_params_value
      end

      alias_method :validate, :validate! # backwards compatibility
    end
  end
end
