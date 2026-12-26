# PastVu 1.1.0 quickstart

You'll write a Ruby script that finds up to three historical photos near
the Golden Gate Bridge in San Francisco. For the first result, you'll
download a thumbnail and count the top-level comments. To explore another
location, change the coordinates in the script.

A second script shows how to search a map area for photos taken during
the bridge's construction in 1936.

## Check your Ruby version

Run `ruby -v` in your terminal. If the command is missing or the version
is below 3.0, install or switch to Ruby 3.0 or later before continuing.
RubyGems, which provides the `gem` command, is included with Ruby. For
installation guidance, see the official [Ruby installation
instructions](https://www.ruby-lang.org/en/documentation/installation/).
You'll need internet access. No API key is required for these examples.

## Install the gem

In an empty directory, run:

```sh
gem install pastvu -v 1.1.0
```

In an existing Bundler project, use `bundle add pastvu --version 1.1.0`
instead and prefix the Ruby commands below with `bundle exec`.

## Find nearby photos

Save this as `nearby.rb`:

```ruby
require "pastvu"

photos = Pastvu.nearest_photos(
  geo: [37.82, -122.469322],
  distance: 1000,
  type: 1,
  limit: 3
)

if photos.none?
  puts "No results found. Try a larger distance."
  exit
end

photos.each do |photo|
  puts "#{photo.cid} — #{photo.title}"
  puts photo.thumbnail
end
```

Run `ruby nearby.rb`. You'll see up to three photos within 1,000 metres,
nearest first. Each entry has a numeric ID (`cid`), a title and a URL
starting with `https://img.pastvu.com/h/`. Open a URL to view the thumbnail.

`geo` takes **latitude, longitude**. In version 1.1.0, set `type` to the
integer `1` for photos or `2` for paintings. Strings such as `"photo"` fail
validation.

To request the next page, call `photos.next`. This sends another request
and returns another collection of results:

```ruby
next_page = photos.next

next_page.each do |photo|
  puts "#{photo.cid} — #{photo.title}"
  puts photo.thumbnail
end
```

## Open the first result and save a thumbnail

Append this block to `nearby.rb` and run `ruby nearby.rb` again:

```ruby
cid = photos.first.cid
details = Pastvu.photo(cid)
puts "Photo page: https://pastvu.com/p/#{cid}"
puts "Original: #{details.original}"

path = "thumbnail-#{cid}.jpg"
unless File.exist?(path)
  details.download(:thumbnail, path).close
  puts "Saved #{path}"
end

comments = Pastvu.comments(cid)
puts "Top-level comments: #{comments.count}"
```

`Pastvu.photo` and `Pastvu.comments` each make a separate API request.
`thumbnail`, `standard` and `original` return URLs. Only `download` writes
the image to disk. The example skips the download if the file exists.

## Query a map area

Save this separate example as `map.rb` and run `ruby map.rb`.
GeoJSON uses **longitude, latitude**, the reverse of `geo` above.
Use string keys for the geometry and repeat the first point to close the ring.

```ruby
require "pastvu"

area = {
  "type" => "Polygon",
  "coordinates" => [[
    [-122.49, 37.80], [-122.45, 37.80],
    [-122.45, 37.84], [-122.49, 37.84],
    [-122.49, 37.80]
  ]]
}

puts "Map mode (local_work: false):"
map = Pastvu.by_bounds(geometry: area, z: 16, local_work: false)
puts "Individual photos: #{map.photos.count}"
map.clusters.each { |cluster| puts "Cluster: #{cluster.c} items" }

puts "Direct matches (local_work: true, year: 1936):"
matches = Pastvu.by_bounds(
  geometry: area, z: 17, local_work: true, year: 1936, year2: 1936
)
matches.photos.each do |photo|
  puts "#{photo.cid} — #{photo.title}"
end

puts "Done."
```

In versions before 1.1.0, `z: 17` or higher automatically switched to
individual-photo results. In 1.1.0, choose the mode explicitly with
`local_work`.

With `local_work: false`, the map response may include individual photos
and clusters. A response may contain clusters even when it has no individual
photos.

With `local_work: true`, the server returns matching photos directly,
without clusters or pagination. Keep the area small because large areas can
return many photos and clusters.

The second request filters the results to photos dated 1936.

## Troubleshoot a request

With the default settings, an empty collection is a successful search.
If a call raises an exception, check where it failed:

| Exception | What to check |
| --- | --- |
| `ArgumentError` | Check parameter types and ranges. For example, `limit` must be between 1 and 30. |
| `Pastvu::Request::Error` | The API returned an HTTP status other than 200. Check the status in the message. |
| `RuntimeError` with `Unexpected response from the server` | The API returned HTTP 200 with a JSON error that has no `result` field. The SDK currently raises a generic `RuntimeError` instead of exposing the original `type`, `code` and `message`. Check the parameters; for a photo lookup, check the `cid` and try another public photo ID. |

See the [Ruby method table](../README.md#usage) and the
[PastVu API reference](https://docs.pastvu.com/en/dev/api) for other filters
and response fields.
