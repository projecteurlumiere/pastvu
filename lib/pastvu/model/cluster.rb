# frozen_string_literal: true

module Pastvu
  class Cluster < Model
    def photo
      Photo.new @attributes["p"]
    end
  end
end
