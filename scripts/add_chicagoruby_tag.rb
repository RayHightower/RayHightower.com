#!/usr/bin/env ruby
# add_chicagoruby_tag.rb
# Usage: ruby scripts/add_chicagoruby_tag.rb
# Run from the root of the RayHightower.com repo (fixtags branch).

require 'yaml'
require 'pathname'
require 'date'

TAG_TO_ADD = 'ChicagoRuby'

# Titles to match (case-insensitive, extra whitespace ignored)
TARGET_TITLES = [
  'ChicagoRuby Expands to BLUE1647 and 1871',
  'Passing the ChicagoRuby Baton',
  'ChicagoRuby Expands to North Shore',
  'BLUE1647, IoT, & ChicagoRuby',
  'Jekyll: ChicagoRuby Hack Night',
  'Thank You, ThoughtWorks!',
  'How to Grow a User Group',
  'ChicagoRuby Video Procedure',
  'When "@" is a Tweet\'s First Character',
  'Wrestling With IoT',
  'Getting Started With Jekyll',
  'Boost Your Skills, Boost Your Network at WindyCityRails',
  'Firefox, 404, and lunr.js',
  'Jekyll + GitHub + Lunr.js',
  'Installing Rubinius Using RVM',
  'Too Soon for Alpha Centauri',
  'The Chicago Polyglot Mingle',
  'Ack 2.0: Written in Perl, Useful With Ruby',
  'IoT for Educators and Students',
  'RVM and Parallella: What a Difference a Shell Makes',
  'Successful Companies Are Built Around Communities',
  '3D Printing at BLUE1647',
  'A Business View of Ruby on Rails',
  'Prep for Parallella\'s 64 Cores: Installing Go on Mac OS X',
  'Apprenticeship Patterns',
  'Highly Effective SEO'
].map { |t| t.strip.downcase }.freeze

POSTS_DIR = Pathname.new('_posts')

def normalize(title)
  title.to_s.strip.downcase.gsub(/\s+/, ' ')
end

def process_file(path)
  content = File.read(path)
  return unless content.start_with?('---')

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

  title = data['title'].to_s
  return unless TARGET_TITLES.include?(normalize(title))

  tags = data['tags'] || data['tag'] || []
  tags = [tags] unless tags.is_a?(Array)
  tags = tags.map(&:to_s).map(&:strip).reject(&:empty?)

  if tags.include?(TAG_TO_ADD)
    puts "ALREADY HAS TAG: #{path} (#{title})"
    return
  end

  tags << TAG_TO_ADD
  tags.uniq!
  tags.sort!

  data['tags'] = tags
  data.delete('tag')

  new_front_matter = YAML.dump(data).sub(/\A---\n/, '').sub(/\n\z/, '')
  new_content = "---\n#{new_front_matter}\n---\n#{body}"

  File.write(path, new_content)
  puts "ADDED TAG: #{path}"
  puts "  Title: #{title}"
  puts "  Tags now: #{tags.inspect}"
end

unless POSTS_DIR.directory?
  abort "Error: #{POSTS_DIR} directory not found. Run this from the repo root."
end

puts "Scanning #{POSTS_DIR} for ChicagoRuby posts…"
Dir.glob(POSTS_DIR.join('*.markdown')).each do |file|
  process_file(file)
end

puts "\nDone."