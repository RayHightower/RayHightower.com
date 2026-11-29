#!/usr/bin/env ruby
require 'yaml'

posts_dir = File.expand_path('../_posts', __dir__)
missing = []

Dir.glob(File.join(posts_dir, '**', '*.{markdown,md}')).sort.each do |path|
  content = File.read(path)
  next unless content =~ /\A---\s*\n(.*?)\n---\s*\n/m

  front_matter = YAML.safe_load($1) || {}
  tags = front_matter['tags']

  if tags.nil? || (tags.is_a?(Array) && tags.empty?) || (tags.is_a?(String) && tags.strip.empty?)
    missing << path
  end
end

if missing.empty?
  puts "All posts have tags."
else
  puts "Posts without tags (#{missing.size}):"
  missing.each { |p| puts p }
end