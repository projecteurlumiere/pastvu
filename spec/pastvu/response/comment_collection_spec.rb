# frozen_string_literal: true

require "set"

RSpec.describe Pastvu::CommentCollection, :vcr do
  subject(:instance) { Pastvu.comments(23314) }

  it "works with enumerable methods" do
    expect(instance.any?).to be(true)
  end

  it "returns a Photo" do
    expect(instance.photo).to be_a Pastvu::Photo
  end

  it "produces Comment class on iteration" do
    set = instance.each_with_object(Set.new) do |comment, set|
      set << comment.class
    end

    expect(set.size).to be(1)
    expect(set.first).to be Pastvu::Comment
  end

  it "populates comment replies as Comment instances" do
    expect(instance.first.replies.first).to be_a Pastvu::Comment
  end

  it "returns hash with all users" do
    expect(instance.users).to be_a(Hash)
    expect(instance.users.values.first).to include("login" => be_a(String))
  end
end
