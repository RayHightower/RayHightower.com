#!/usr/bin/env ruby
require 'yaml'

TAGS_TO_REMOVE = %w[
  Art Books C Clojure Communityy FIRST Fintech
  Functional_Programming Go Gratitude Health JavaScript
  Jetson_Nano Ken_McElroy Leadersahip Marathon Martial_Arts
  NodeJS Open_Source Partnership Pine64 Scouting TDD
  Tesla UXD Urgency WindyCityDB iPadOS video
].freeze

Dir.glob('_posts/**/*.markdown') do |path|
  content = File.read(path)
  if content =~ /\A---\s*\n(.*?)\n---\s*\n/m
    front_matter = YAML.load($1)
    if front_matter.is_a?(Hash) && front_matter['tags']
      tags = Array(front_matter['tags']).map(&:to_s)
      original = tags.dup
      tags.reject! { |t| TAGS_TO_REMOVE.include?(t) }
      if tags != original
        front_matter['tags'] = tags
        new_yaml = front_matter.to_yaml.sub(/\A---\n/, '').sub(/\n\.\.\.\n\z/, "\n")
        new_content = content.sub(/\A---\s*\n.*?\n---\s*\n/m, "---\n#{new_yaml}---\n")
        File.write(path, new_content)
        puts "Updated: #{path}"
      end
    end
  end
end
