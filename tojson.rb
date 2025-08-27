#!/usr/bin/env ruby
require "json"

data = { "key" => "value\nwith newline", "nested" => { "a" => "b" } }
STDOUT.write JSON.generate(data)
