# frozen_string_literal: true

RSpec.describe Pastvu::Comment, :vcr do
  let(:response) { Pastvu.comments(23314) }

  subject(:instance) { response.first }

  let(:source) { response.to_hash["result"]["comments"].first }

  it "responds to supplied hash parameters as methods" do
    source.each do |key, value|
      snake_key = instance.send(:snakecase, key)

      expect(instance).to respond_to(snake_key)
      expect(instance.send(snake_key)).to eq(value)
    end
  end

  it "responds to supplied hash parameters as methods dynamically" do
    comment = described_class.new(instance.to_hash.merge(unknown_attribute: 0))

    expect(comment.unknown_attribute).to eq(0)
  end

  it "returns replies as Comment class" do
    expect(instance.replies.first).to be_a Pastvu::Comment
  end

  it "returns comments as mere Array of Hashes" do
    expect(instance.comments).to be_a Array
    expect(instance.comments.first).to be_a Hash
  end

  it "returns hash" do
    expected = source.each_with_object({}) do |(key, value), hash|
      hash[instance.send(:camelize, instance.send(:snakecase, key)).to_sym] = value
    end

    expect(instance.to_hash).to eq(expected)
  end

  it "returns json" do
    expect(instance.to_json).to be_a String
    expect(JSON.parse(instance.to_json)).to eq(instance.to_hash.transform_keys(&:to_s))
  end

  context "when shallowly snakecasing/camelizing attributes" do
    subject(:reply) { described_class.new(source_reply.merge("lastChanged" => last_changed)) }

    let(:source_reply) { source["comments"].first }

    let(:last_changed) { 1458538239566 }

    it "snakecases variables" do
      expect(reply.last_changed).to be_an(Integer)
      expect { reply.lastChanged }.to raise_error(NoMethodError)
    end

    it "does not camelizes variables when returns hash" do
      expect(reply.to_hash).to eq(source_reply.merge("lastChanged" => last_changed).transform_keys(&:to_sym))
    end
  end
end
