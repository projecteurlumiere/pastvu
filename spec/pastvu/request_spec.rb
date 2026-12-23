# frozen_string_literal: true

require "tempfile"

RSpec.describe Pastvu::Request do
  let(:temp_img) { Tempfile.create("pastvu_request_spec_download") }
  let(:uri) { "https://doesnotexist.com/some_file.jpeg" }

  after do
    temp_img.close
    File.delete(temp_img)
  end

  it "makes API requests with the user_agent specified in config" do
    stub_request(:get, /api\.pastvu\.com\/api2/)

    described_class.new("photo.giveForPage", { cid: 5 })

    expect(WebMock).to have_requested(:get, /api\.pastvu\.com\/api2/)
      .with(headers: { "User-Agent" => Pastvu.config.user_agent })
  end

  it "downloads with the user_agent specified in config" do
    stub_request(:get, uri)

    described_class.download(uri, temp_img.path)

    expect(WebMock).to have_requested(:get, uri)
      .with(headers: { "User-Agent" => Pastvu.config.user_agent })
  end
end
