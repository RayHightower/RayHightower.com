#!/usr/bin/env ruby
# update_tags.rb
# Usage: ruby scripts/update_tags.rb
# Run from the root of the RayHightower.com repo.

require 'yaml'
require 'pathname'
require 'date'

# ---------------------------------------------------------------------------
# Mapping: OLDTAG => NEWTAG or [NEWTAG1, NEWTAG2, ...]
# ---------------------------------------------------------------------------
REPLACEMENTS = {
  'Node.js'     => 'Software_Dev',
  'OpenROV'     => 'IoT',
  'Rails'       => 'Ruby',
  'RubyMotion'  => ['Ruby', 'iOS'],
  'Git'         => 'Software_Dev',
  'GPU'         => 'HPC'
}.freeze

POSTS_DIR = Pathname.new('_posts')

def process_file(path)
  content = File.read(path)
  return unless content.start_with?('---')

  # Split front matter from body
  parts = content.split(/^---\s*$/, 3)
  return unless parts.size >= 3

  front_matter = parts[1]
  body         = parts[2]

  begin
    data = YAML.safe_load(front_matter, permitted_classes: [Date, Time]) || {}
  rescue Psych::SyntaxError => e
    puts "SKIP (bad YAML): #{path} — #{e.message}"
    return
  end

  tags = data['tags'] || data['tag'] || []
  tags = [tags] unless tags.is_a?(Array)
  tags = tags.map(&:to_s).map(&:strip).reject(&:empty?)

  original_tags = tags.dup
  changed = false

  REPLACEMENTS.each do |old_tag, new_tags|
    next unless tags.include?(old_tag)

    tags.delete(old_tag)
    Array(new_tags).each do |new_tag|
      tags << new_tag unless tags.include?(new_tag)
    end
    changed = true
  end

  return unless changed

  # Clean & unique
  tags.uniq!
  tags.sort!   # optional, but makes diffs nicer

  data['tags'] = tags
  data.delete('tag') # prefer the plural form

  new_front_matter = YAML.dump(data).sub(/\A---\n/, '').sub(/\n\z/, '')
  new_content = "---\n#{new_front_matter}\n---\n#{body}"

  File.write(path, new_content)
  puts "UPDATED: #{path}"
  puts "  #{original_tags.inspect} → #{tags.inspect}"
end

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
unless POSTS_DIR.directory?
  abort "Error: #{POSTS_DIR} directory not found. Run this from the repo root."
end

puts "Scanning #{POSTS_DIR}…"
Dir.glob(POSTS_DIR.join('**/*.{markdown,md}')).each do |file|
  process_file(file)
end

puts "\nDone."