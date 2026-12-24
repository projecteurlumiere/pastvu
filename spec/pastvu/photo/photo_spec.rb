# frozen_string_literal: true

require "tempfile"
require "fileutils"

RSpec.describe Pastvu::Photo, :vcr do
  let(:response) { Pastvu.photo_info(449459) }

  subject(:instance) { response.to_photo }

  let(:source) { response.to_hash["result"]["photo"] }

  it "responds to supplied hash parameters as methods" do
    source.each do |key, value|
      snake_key = instance.send(:snakecase, key)

      expect(instance).to respond_to(snake_key)
      expect(instance.send(snake_key)).to eq(value)
    end
  end

  it "responds to supplied hash parameters as methods dynamically" do
    photo = described_class.new(instance.to_hash.merge(unknown_attribute: 0))

    expect(photo.unknown_attribute).to eq(0)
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

  context "when requesting new objects", :vcr do
    it "returns a new Photo instance with full information" do
      expect(instance.reload).to be_a Pastvu::Photo
    end

    it "returns comments for a relevant photo" do
      expect(instance.comments).to be_a Pastvu::CommentCollection
    end
  end

  context "when providing links" do
    it "returns standard size file link" do
      expect(instance.standard).to start_with("https://img.pastvu.com/d/").and end_with(instance.file)
    end

    it "returns original size file link" do
      expect(instance.original).to start_with("https://img.pastvu.com/a/").and end_with(instance.file)
    end

    it "returns thumbnail size file link" do
      expect(instance.thumbnail).to end_with(instance.file)
      expect(instance.thumb).to eq(instance.thumbnail)
    end
  end

  context "when downloading" do
    let(:temp_img) { Tempfile.create("pastvu_photo_spec_download.jpeg") }

    before do
      [instance.standard, instance.original, instance.thumbnail].each do |link|
        stub_request(:get, link).
          to_return(body: File.open(temp_img))
      end
    end

    after do
      temp_img.close
      File.delete(temp_img)
    end

    it "downloads the requested photo in all sizes" do
      %i[standard original thumbnail thumb].each do |size|
        downloaded_file = instance.download(size, "test.jpeg")
        expect(FileUtils.identical?(downloaded_file, File.open(temp_img))).to be(true)
      ensure
        File.delete(downloaded_file)
      end
    end

    it "raises ArgumentError if size for download is not in :standard, :original, :thumbnail, :thumb" do
      expect { instance.download(:stondard, "test.jpeg") }.to raise_error(ArgumentError)
    end

    it "raises ArgumentError unless path ends with .jpg or .jpeg" do
      expect { instance.download(:thumb, "test.mpeg") }.to raise_error(ArgumentError)
    end
  end
end
