# frozen_string_literal: true

RSpec.describe Pastvu::BoundsResponse do
  let(:moscow_polygon) { JSON.parse('{"type":"Polygon","coordinates":[[[37.29034423828125,55.56902805913944],[37.95501708984375,55.56902805913944],[37.95501708984375,55.92150795277898],[37.29034423828125,55.92150795277898],[37.29034423828125,55.56902805913944]]]}') }
  let(:golden_gate_polygon) { JSON.parse('{"type":"Polygon","coordinates":[[[-122.4798,37.815],[-122.4765,37.815],[-122.4765,37.8215],[-122.4798,37.8215],[-122.4798,37.815]]]}') }

  context "when clusters and photos are present", :vcr do
    subject(:instance) { Pastvu.by_bounds(geometry: moscow_polygon, z: 12) }

    it "returns non-empty ClusterCollection" do
      expect(instance.clusters).to be_a Pastvu::ClusterCollection
      expect(instance.clusters.any?).to be(true)
    end

    it "returns non-empty PhotoCollection" do
      expect(instance.photos).to be_a Pastvu::PhotoCollection
      expect(instance.photos.any?).to be(true)
    end
  end

  context "when clusters only are present", :vcr do
    subject(:instance) { Pastvu.by_bounds(geometry: moscow_polygon, z: 11) }

    it "returns non-empty ClusterCollection" do
      expect(instance.clusters).to be_a Pastvu::ClusterCollection
      expect(instance.clusters.any?).to be(true)
    end

    it "returns empty PhotoCollection" do
      expect(instance.photos).to be_a Pastvu::PhotoCollection
      expect(instance.photos.none?).to be(true)
    end
  end

  context "when photos only are present", :vcr do
    subject(:instance) { Pastvu.by_bounds(geometry: golden_gate_polygon, z: 17, localWork: true) }

    it "returns non-empty PhotoCollection" do
      expect(instance.photos).to be_a Pastvu::PhotoCollection
      expect(instance.photos.any?).to be(true)
    end

    it "returns empty ClusterCollection" do
      expect(instance.clusters).to be_a Pastvu::ClusterCollection
      expect(instance.clusters.none?).to be(true)
    end
  end
end
