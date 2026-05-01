# nc_rb_api

[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/n-at-han-k/nc_rb_api)

A transparent Ruby client for the Nextcloud API, covering both OCS (REST) and WebDAV endpoints.

## Requirements

- Ruby >= 3.1

## Installation

Add the gem to your `Gemfile`:

```ruby
gem "nc_rb_api", path: "/path/to/nc_rb_api"
```

Then run:

```sh
bundle install
```

## Testing

Tests use Minitest with VCR cassettes for HTTP replay. Run the full suite with:

```sh
bundle exec rake test
```

By default tests play back pre-recorded cassettes and require no running server. To re-record cassettes against a live Nextcloud instance, set the following environment variables:

```sh
export NC_TEST_URL=http://localhost:8080
export NC_TEST_USER=admin
export NC_TEST_PASSWORD=admin
export VCR_RECORD_MODE=new_episodes

bundle exec rake test
```
