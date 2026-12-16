#!/usr/bin/env ruby
# scripts/list_unpublished_with_tags.rb
# Lists every post marked published: false and the tags it carries.

require 'yaml'
require 'date'

posts_dir = File.expand_path('../_posts', __dir__)
unless Dir.exist?(posts_dir)
  puts "Could not find _posts directory at #{posts_dir}"
  exit 1
end

unpublished = []

Dir.glob(File.join(posts_dir, '*.{markdown,md}')).sort.each do |path|
  content = File.read(path)
  next unless content =~ /\A---\s*\n(.*?)\n---\s*\n/m

  begin
    front = YAML.safe_load(
      $1,
      permitted_classes: [Date, Time],
      aliases: true
    )
  rescue Psych::Exception => e
    puts "YAML error in #{File.basename(path)}: #{e.message}"
    next
  end

  next unless front.is_a?(Hash)
  next unless front['published'] == false

  tags = front['tags'] || front['tag'] || []
  tags = [tags] unless tags.is_a?(Array)
  tags = tags.map(&:to_s).map(&:strip).reject(&:empty?)

  unpublished << {
    file: File.basename(path),
    title: front['title'] || '(no title)',
    tags: tags
  }
end

if unpublished.empty?
  puts "No posts marked published: false."
  exit 0
end

puts "Posts marked published: false (#{unpublished.size}):"
puts "-" * 60

unpublished.each do |post|
  tag_list = post[:tags].empty? ? "(none)" : post[:tags].join(", ")
  puts "#{post[:file]}"
  puts "  Title: #{post[:title]}"
  puts "  Tags:  #{tag_list}"
  puts
end