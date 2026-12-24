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

  it "raises Request::Error with method, params and path when server responds with non-200" do
    stub_request(:get, /api\.pastvu\.com\/api2/).to_return(status: 400)

    expect { described_class.new("photo.giveForPage", { cid: 5 }) }.to raise_error(
      described_class::Error,
      /Unexpected response from the server: 400\n\s*method: photo\.giveForPage\n\s*params: \{"cid":5\}\n\s*path:\s*api\.pastvu\.com\/api2/
    )
  end

  it "does not raise when ensure_successful_responses is disabled" do
    Pastvu.configure { |c| c.ensure_successful_responses = false }

    stub_request(:get, /api\.pastvu\.com\/api2/).to_return(status: 400)

    expect { described_class.new("photo.giveForPage", { cid: 5 }) }.not_to raise_error
  ensure
    Pastvu.config.reset!
  end
end
