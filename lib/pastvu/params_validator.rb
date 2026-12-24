# frozen_string_literal: true

module Pastvu
  module ParamsValidator
    def self.validate!(params, method = nil)
      TypeCheck.validate(params, method) if Pastvu.config.check_params_type
      ValueCheck.validate(params, method) if Pastvu.config.check_params_value
    end
  end
end
