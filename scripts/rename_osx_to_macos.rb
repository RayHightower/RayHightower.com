#!/usr/bin/env ruby
require 'yaml'

posts_dir = File.expand_path('../_posts', __dir__)
changed = 0
skipped = 0

puts "Scanning posts for OS_X tag..."

Dir.glob(File.join(posts_dir, '**', '*.{markdown,md}')).sort.each do |path|
  content = File.read(path)
  next unless content =~ /\A---\s*\n(.*?)\n---\s*\n/m

  front_matter = YAML.load($1) || {}
  tags = front_matter['tags']

  unless tags
    skipped += 1
    next
  end

  tags = Array(tags).map(&:to_s)
  if tags.include?('OS_X')
    tags.map! { |t| t == 'OS_X' ? 'macOS' : t }
    front_matter['tags'] = tags

    new_yaml = front_matter.to_yaml.sub(/\A---\n/, '').sub(/\n\.\.\.\n\z/, "\n")
    new_content = content.sub(/\A---\s*\n.*?\n---\s*\n/m, "---\n#{new_yaml}---\n")
    File.write(path, new_content)

    changed += 1
    puts "Updated: #{path}"
  else
    skipped += 1
  end
end

puts "Done. Updated #{changed} posts, skipped #{skipped}."

# Run it from the repo root:
# bash
# ruby scripts/rename_osx_to_macos.rb
# It prints each file it changes and a final summary. Only posts that actually contain the OS_X tag are rewritten.

