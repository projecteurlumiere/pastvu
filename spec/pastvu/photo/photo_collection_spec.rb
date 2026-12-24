# frozen_string_literal: true

require "set"

RSpec.describe Pastvu::PhotoCollection do
  context "when fetched from the API", :vcr do
    subject(:instance) { Pastvu.nearest_photos(geo: [37.82, -122.469322], limit: 12, except: 228481) }

    it "works with enumerable methods" do
      expect(instance.count).to eq(12)
    end

    it "produces Photo class on iteration" do
      set = instance.each_with_object(Set.new) do |photo, set|
        set << photo.class
      end

      expect(set.size).to be(1)
      expect(set.first).to be Pastvu::Photo
    end
  end

  context "when asking for photos by bounds" do
    subject(:instance) { described_class.new({ "result" => { "photos" => [] } }) }

    it "raises if next is called" do
      expect { instance.next }.to raise_error(RuntimeError)
    end
  end

  context "when asking for nearest photos" do
    let(:photos_hash) { { "result" => { "photos" => [] } } }

    it "makes a request for next 30 photos" do
      collection = described_class.new(photos_hash, { geo: [10.0, 20.0], limit: 30 })

      expect(Pastvu).to receive(:nearest_photos) do |args|
        expect(args[:skip]).to eq(30)
      end

      collection.next
    end

    it "makes a request for next photos when some photos are already skipped" do
      collection = described_class.new(photos_hash, { geo: [10.0, 20.0], limit: 30, skip: 30 })

      expect(Pastvu).to receive(:nearest_photos) do |args|
        expect(args[:skip]).to eq(60)
      end

      collection.next
    end

    it "makes a request for a custom number of photos" do
      collection = described_class.new(photos_hash, { geo: [10.0, 20.0], limit: 30 })

      expect(Pastvu).to receive(:nearest_photos) do |args|
        expect(args[:skip]).to eq(5)
      end

      collection.next(5)
    end

    it "raises error if asked more than 30 photos or less than one" do
      collection = described_class.new(photos_hash, { geo: [10.0, 20.0], limit: 30 })

      expect { collection.next(1.5) }.to raise_error(ArgumentError)
      expect { collection.next(31) }.to raise_error(ArgumentError)
      expect { collection.next(0) }.to raise_error(ArgumentError)
      expect { collection.next(-1) }.to raise_error(ArgumentError)
    end
  end
end
