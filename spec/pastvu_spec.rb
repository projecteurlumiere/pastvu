# frozen_string_literal: true

RSpec.describe Pastvu do
  let(:polygon_hash) { JSON.parse('{"type":"Polygon","coordinates":[[[37.29034423828125,55.56902805913944],[37.95501708984375,55.56902805913944],[37.95501708984375,55.92150795277898],[37.29034423828125,55.92150795277898],[37.29034423828125,55.56902805913944]]]}') }
  let(:polygon_json) { polygon_hash.to_json }
  let(:golden_gate_polygon) { JSON.parse('{"type":"Polygon","coordinates":[[[-122.4798,37.815],[-122.4765,37.815],[-122.4765,37.8215],[-122.4798,37.8215],[-122.4798,37.815]]]}') }

  it "has a version number" do
    expect(described_class::VERSION).not_to be nil
  end

  context "when server returns error", :vcr do
    before { Pastvu.config.reset! }
    after { Pastvu.config.reset! }

    let(:nonexistent_cid) { 999_999_999_999 }

    it "raises RuntimeError" do
      expect { described_class.photo_info(nonexistent_cid) }.to raise_error(RuntimeError)
    end

    it "does not raise RuntimeError if configured (via config)" do
      described_class.config.ensure_successful_responses = false
      expect { described_class.photo_info(nonexistent_cid) }.not_to raise_error
    end

    it "does not raise RuntimeError if configured (via configure block)" do
      described_class.configure do |c|
        c.ensure_successful_responses = false
      end
      expect { described_class.photo_info(nonexistent_cid) }.not_to raise_error
    end
  end

  context "when requesting photo information", :vcr do
    it "returns BasicResponse" do
      expect(described_class.photo_info(5)).to be_a(Pastvu::InformationResponse)
    end

    it "returns the same thing when called with alias" do
      original_res = described_class.photo_info(5).class
      alias_res = described_class.photo_give_for_page(5).class
      expect(original_res).to eq(alias_res)
    end

    it "returns Photo" do
      expect(described_class.photo_info(5).to_photo).to be_a(Pastvu::Photo)
      expect(described_class.photo(5)).to be_a(Pastvu::Photo)
    end

    it "returns json" do
      json = JSON.parse(described_class.photo_info(5).to_json)

      expect(json.keys).to contain_exactly("result", "rid")
      expect(json["result"]).to include("photo" => include("cid" => be_an(Integer)))
    end

    it "returns hash" do
      hash = described_class.photo_info(5).to_hash

      expect(hash.keys).to contain_exactly("result", "rid")
      expect(hash["result"]).to include("photo" => include("cid" => be_an(Integer)))
    end

    it "raises ArgumentError when supplied id is not integer" do
      expect { described_class.photo_info("5") }.to raise_error(ArgumentError)
    end

    it "raises ArgumentError when supplied id is less than one" do
      expect { described_class.photo_info(0) }.to raise_error(ArgumentError)
      expect { described_class.photo_info(-100) }.to raise_error(ArgumentError)
    end

    it "returns modified data if response hash was modified" do
      new_hash = { random: "stuff" }
      instance = described_class.photo_info(5)
      instance.hash = new_hash

      expect(instance.to_json).to eq(JSON.dump(new_hash))
      expect(instance.to_hash).to eq(new_hash)
    end

    it "returns modified data if response json was modified" do
      new_json = JSON.dump({ random: "stuff" })
      instance = described_class.photo_info(5)
      instance.json = new_json

      expect(instance.to_hash).to eq(JSON.parse(new_json))
      expect(instance.to_json).to eq(new_json)
    end
  end

  context "when requesting comments for a photo", :vcr do
    it "returns CommentCollection" do
      expect(described_class.comments(23314)).to be_a(Pastvu::CommentCollection)
    end

    it "returns the same thing when called with alias" do
      original_res = described_class.comments(5).class
      alias_res = described_class.comment_give_for_obj(5).class
      expect(original_res).to eq(alias_res)
    end

    it "supports cid passed as keyword argument" do
      expect(described_class.comments(cid: 23314)).to be_a(Pastvu::CommentCollection)
    end

    it "returns json" do
      json = JSON.parse(described_class.comments(23314).to_json)

      expect(json.keys).to contain_exactly("result", "rid")
      expect(json["result"]).to include("comments" => be_an(Array))
      expect(json["result"]).to include("users" => be_a(Hash))
    end

    it "returns hash" do
      hash = described_class.comments(23314).to_hash

      expect(hash.keys).to contain_exactly("result", "rid")
      expect(hash["result"]).to include("comments" => be_an(Array))
      expect(hash["result"]).to include("users" => be_a(Hash))
    end

    it "raises ArgumentError when supplied id is not integer" do
      expect { described_class.comments("23314") }.to raise_error(ArgumentError)
    end
  end

  context "when requesting nearest photos", :vcr do
    it "returns PhotoCollection" do
      expect(described_class.nearest_photos(geo: [37.82, -122.469322], limit: 12, except: 228481)).to be_a(Pastvu::PhotoCollection)
    end

    it "returns PhotoCollection when type is given as integer" do
      expect(described_class.nearest_photos(geo: [37.82, -122.469322], limit: 12, except: 228481, type: 2)).to be_a(Pastvu::PhotoCollection)
    end

    it "returns the same thing when called with alias" do
      original_res = described_class.nearest_photos(geo: [37.82, -122.469322], limit: 12, except: 228481).class
      alias_res = described_class.photo_give_nearest_photos(geo: [37.82, -122.469322], limit: 12, except: 228481).class
      expect(original_res).to eq(alias_res)
    end

    it "returns json" do
      json = JSON.parse(described_class.nearest_photos(geo: [37.82, -122.469322], limit: 12, except: 228481).to_json)

      expect(json.keys).to contain_exactly("result", "rid")
      expect(json["result"]).to include("photos" => be_an(Array))
    end

    it "returns hash" do
      hash = described_class.nearest_photos(geo: [37.82, -122.469322], limit: 12, except: 228481).to_hash

      expect(hash.keys).to contain_exactly("result", "rid")
      expect(hash["result"]).to include("photos" => be_an(Array))
    end
  end

  context "when requesting photos by bounds", :vcr do
    describe "when geojson hash is an argument" do
      it "returns BoundsResponse" do
        expect(described_class.by_bounds(geometry: polygon_hash, z: 11)).to be_a(Pastvu::BoundsResponse)
      end

      it "returns the same thing when called with alias" do
        original_res = described_class.by_bounds(geometry: polygon_hash, z: 11).class
        alias_res = described_class.photo_get_by_bounds(geometry: polygon_hash, z: 11).class
        expect(original_res).to eq(alias_res)
      end

      it "returns json" do
        json = JSON.parse(described_class.by_bounds(geometry: polygon_hash, z: 11).to_json)

        expect(json.keys).to contain_exactly("result", "rid")
        expect(json["result"]).to include("photos" => be_an(Array), "clusters" => be_an(Array), "z" => 11)
      end

      it "returns hash" do
        hash = described_class.by_bounds(geometry: polygon_hash, z: 11).to_hash

        expect(hash.keys).to contain_exactly("result", "rid")
        expect(hash["result"]).to include("photos" => be_an(Array), "clusters" => be_an(Array), "z" => 11)
      end
    end

    describe "when geojson string is argument" do
      it "returns BoundsResponse" do
        expect(described_class.by_bounds(geometry: polygon_json, z: 11)).to be_a(Pastvu::BoundsResponse)
      end

      it "returns json" do
        json = JSON.parse(described_class.by_bounds(geometry: polygon_json, z: 11).to_json)

        expect(json.keys).to contain_exactly("result", "rid")
        expect(json["result"]).to include("photos" => be_an(Array), "clusters" => be_an(Array), "z" => 11)
      end

      it "returns hash" do
        hash = described_class.by_bounds(geometry: polygon_json, z: 11).to_hash

        expect(hash.keys).to contain_exactly("result", "rid")
        expect(hash["result"]).to include("photos" => be_an(Array), "clusters" => be_an(Array), "z" => 11)
      end
    end

    it "raises ArgumentError when geojson geometry type is neither polygon nor multypolygon" do
      polygon_hash["type"] = "Point"
      polygon_json = JSON.dump(polygon_hash)

      expect { described_class.by_bounds(geometry: polygon_hash, z: 11) }.to raise_error(ArgumentError)
      expect { described_class.by_bounds(geometry: polygon_json, z: 11) }.to raise_error(ArgumentError)
    end

    it "raises ArgumentError when geojson geometry type is incorrect geometry" do
      polygon_hash["type"] = "solopolygon"
      polygon_json = JSON.dump(polygon_hash)

      expect { described_class.by_bounds(geometry: polygon_hash, z: 11) }.to raise_error(ArgumentError)
      expect { described_class.by_bounds(geometry: polygon_json, z: 11) }.to raise_error(ArgumentError)
    end

    it "raises ArgumentError when zoom is less than one" do
      expect { described_class.by_bounds(geometry: polygon_hash, z: 0) }.to raise_error(ArgumentError)
    end

    it "raises ArgumentError when only one of year and year2 is given" do
      expect { described_class.by_bounds(geometry: polygon_hash, z: 11, year: 1900) }.to raise_error(ArgumentError)
      expect { described_class.by_bounds(geometry: polygon_hash, z: 11, year2: 1950) }.to raise_error(ArgumentError)
    end

    it "raises ArgumentError when year is greater than year2" do
      expect { described_class.by_bounds(geometry: polygon_hash, z: 11, year: 1950, year2: 1900) }.to raise_error(ArgumentError)
    end

    it "passes localWork parameter when given" do
      json = JSON.parse(described_class.by_bounds(geometry: golden_gate_polygon, z: 17, local_work: true).to_json)

      expect(json.keys).to contain_exactly("result", "rid")
      expect(json["result"]).to include("photos" => be_an(Array), "z" => 17)
    end
  end
end
