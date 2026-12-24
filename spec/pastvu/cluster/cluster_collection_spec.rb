# frozen_string_literal: true

require "set"

RSpec.describe Pastvu::ClusterCollection, :vcr do
  subject(:instance) { Pastvu.by_bounds(geometry: polygon_hash, z: 11).clusters }

  let(:polygon_hash) { JSON.parse('{"type":"Polygon","coordinates":[[[37.29034423828125,55.56902805913944],[37.95501708984375,55.56902805913944],[37.95501708984375,55.92150795277898],[37.29034423828125,55.92150795277898],[37.29034423828125,55.56902805913944]]]}') }

  it "works with enumerable methods" do
    expect(instance.any?).to be(true)
  end

  it "produces Cluster class on iteration" do
    set = instance.each_with_object(Set.new) do |cluster, set|
      set << cluster.class
    end

    expect(set.size).to be(1)
    expect(set.first).to be Pastvu::Cluster
  end
end
