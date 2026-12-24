# frozen_string_literal: true

RSpec.describe Pastvu::Cluster, :vcr do
  let(:polygon_hash) { JSON.parse('{"type":"Polygon","coordinates":[[[37.29034423828125,55.56902805913944],[37.95501708984375,55.56902805913944],[37.95501708984375,55.92150795277898],[37.29034423828125,55.92150795277898],[37.29034423828125,55.56902805913944]]]}') }

  let(:response) { Pastvu.by_bounds(geometry: polygon_hash, z: 11) }

  subject(:instance) { response.clusters.first }

  let(:source) { response.to_hash["result"]["clusters"].first }

  it "responds to supplied hash parameters as methods" do
    source.each do |key, value|
      snake_key = instance.send(:snakecase, key)

      expect(instance).to respond_to(snake_key)
      expect(instance.public_send(snake_key)).to eq(value)
    end
  end

  it "responds to supplied hash parameters as methods dynamically" do
    cluster = described_class.new(instance.to_hash.merge(unknown_attribute: 0))

    expect(cluster.unknown_attribute).to eq(0)
  end

  it "returns photo class" do
    expect(instance.photo).to be_a Pastvu::Photo
  end

  it "returns photo class that contains correct hash" do
    expect(instance.photo.to_hash).to eq(instance.to_hash[:p].transform_keys(&:to_sym))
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
end
