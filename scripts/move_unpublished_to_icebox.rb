#!/usr/bin/env ruby
# scripts/move_unpublished_to_icebox.rb
# Moves every post marked published: false into _posts/_icebox/

require 'yaml'
require 'date'
require 'fileutils'

posts_dir   = File.expand_path('../_posts', __dir__)
icebox_dir  = File.join(posts_dir, '_icebox')

unless Dir.exist?(posts_dir)
  puts "Could not find _posts directory at #{posts_dir}"
  exit 1
end

FileUtils.mkdir_p(icebox_dir)

moved = []

Dir.glob(File.join(posts_dir, '*.{markdown,md}')).sort.each do |path|
  # Skip anything already inside a subdirectory
  next unless File.dirname(path) == posts_dir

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

  filename = File.basename(path)
  destination = File.join(icebox_dir, filename)

  FileUtils.mv(path, destination)
  moved << filename
  puts "Moved: #{filename}"
end

if moved.empty?
  puts "No posts marked published: false were found in _posts/."
else
  puts
  puts "Moved #{moved.size} post(s) into _posts/_icebox/"
end