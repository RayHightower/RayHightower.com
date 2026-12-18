#!/usr/bin/env ruby
# scripts/add_windycityrails_tag.rb
#
# Adds the "WindyCityRails" tag to the YAML front matter of selected posts.
# Run from the root of the RayHightower.com repo.
#
# Usage:
#   ruby scripts/add_windycityrails_tag.rb

require 'yaml'
require 'pathname'

TAG = 'WindyCityRails'
POSTS_DIR = Pathname.new('_posts')

# Titles to target (partial matches are fine; matching is case-insensitive)
TARGET_TITLES = [
  'WindyCityRails and You',
  'Nantucket or WindyCityRails',
  'Boost Your Skills, Boost Your Network at WindyCityRails',
  'Unleash Your Awesomeness at WindyCityRails',
  'WindyCityRails 2015 Recap',
  'Be Awesome. Tackle Big League Problems at WindyCityRails',
  'Youth Program Recap',
  'PechaKucha: Developer Education at TableXI',
  'Wanted: Community Manager',
  'Passing the ChicagoRuby Baton',
  'Thank You, ThoughtWorks!',
  'How to Grow a User Group',
  'Too Soon for Alpha Centauri',
  'Madison Ruby 2013',
  'The Lambda Jam 2015 Experience',
  'Successful Companies Are Built Around Communities',
  'A Business View of Ruby on Rails',
  'ChicagoRuby Expands to BLUE1647 and 1871',
  'MacBooks, Lasers, Art, & Science'
].map(&:downcase)

def normalize(str)
  str.to_s.downcase.gsub(/[^a-z0-9]+/, ' ').strip
end

def matches_target?(title)
  norm_title = normalize(title)
  TARGET_TITLES.any? { |target| norm_title.include?(normalize(target)) }
end

updated = 0
skipped = 0
not_found = []

Dir.glob(POSTS_DIR.join('**/*.markdown')).each do |path|
  content = File.read(path)
  parts = content.split(/^---\s*$/, 3)
  next unless parts.size >= 3

  front_matter_raw = parts[1]
  body = parts[2]

  begin
    data = YAML.safe_load(front_matter_raw, permitted_classes: [Date, Time]) || {}
  rescue Psych::SyntaxError => e
    puts "YAML error in #{path}: #{e.message}"
    next
  end

  title = data['title'].to_s
  next unless matches_target?(title)

  tags = Array(data['tags']).map(&:to_s)
  if tags.include?(TAG)
    puts "Already tagged: #{title}"
    skipped += 1
    next
  end

  tags << TAG
  data['tags'] = tags

  # Rebuild front matter while preserving readability
  new_front_matter = data.to_yaml
  # Remove the trailing "---\n" that to_yaml adds and the leading "---\n"
  new_front_matter = new_front_matter.sub(/\A---\n/, '').sub(/\n---\n\z/, '')

  new_content = "---\n#{new_front_matter}\n---#{body}"
  File.write(path, new_content)

  puts "Updated: #{title}  (#{File.basename(path)})"
  updated += 1
end

puts "\nDone."
puts "Updated: #{updated}"
puts "Already had tag: #{skipped}"
puts "Targets not matched: #{not_found.size}" unless not_found.empty?