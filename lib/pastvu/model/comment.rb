# frozen_string_literal: true

module Pastvu
  class Comment < Model
    def replies
      @replies ||= populate_replies
    end

    private

    def populate_replies
      comments = @attributes["comments"]

      return [] unless comments

      comments.map { |comment| Comment.new comment }
    end
  end
end
