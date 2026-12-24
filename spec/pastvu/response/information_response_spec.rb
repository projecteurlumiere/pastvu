# frozen_string_literal: true

RSpec.describe Pastvu::InformationResponse, :vcr do
  subject(:instance) { Pastvu.photo_info(5) }

  it "returns Photo class" do
    expect(instance.to_photo).to be_a Pastvu::Photo
  end

  it "returns Photo class that works" do
    photo = instance.to_photo

    expect(photo.thumb).to start_with("https://img.pastvu.com/h/").and end_with(photo.file)
  end
end
