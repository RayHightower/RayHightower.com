require ::File.expand_path('../config/environment', __FILE__)
require 'rake'
require 'active_support'
require 'active_support/core_ext'
require 'fileutils'
require 'yaml'

namespace :gen do
  desc "Create an empty post in /_posts, e.g., rake gen:post T='This is a Sample Title'"
  task :post do
    err_mes = "Must specificy post TITLE, e.g., rake gen:post T='This is a Sample Title'"
    raise err_mes unless ENV.has_key?('T')
    post_title = ENV['T'] # Title of the artilce. 
    date = ENV['D'] || Date.today.to_s # Now we can date the articles in the future!
    base_filename = ENV['FN'] || ENV['T'].downcase.gsub(/\s+/, "-")
    post_filename = date + "-" + base_filename + ".markdown" # Use dash, not underscore, in filename.
    post_path = APP_ROOT.join('../_posts', post_filename)
    file_exists_mes = "ERROR: post file '#{post_path}' already exists"
    tags = ENV['TAGS'] || "Business"
    tag_str = ""
    tags = tags.split(",").each { |tag| tag_str << '- ' + tag + "\n" }
    tag_str.chomp!
 
    raise file_exists_mes if File.exist?(post_path)
 
    puts "Created #{post_path}"
    File.open(post_path, 'w+') do |f|
      f.write(<<-EOF.strip_heredoc)
---
layout: post
title:  #{post_title}
date:   #{date}
comments: true
tags: 
published: false
---
 
Content for #{post_title} goes here.
 
EOF
    end
  end
end

desc "Build site, refresh committed tag pages, and show accurate count comparison"
task :build do
  puts "Building site..."
  sh "bundle exec jekyll build"

  puts "Refreshing tags/ folder..."
  FileUtils.rm_rf("tags")
  FileUtils.cp_r("_site/tags", "tags")

  puts "\nCount comparison (YAML front-matter vs generated pages):"

  # Build accurate counts from YAML front-matter (published posts only)
  tag_counts = Hash.new(0)
  Dir.glob('_posts/**/*.{markdown,md}').each do |path|
    content = File.read(path)
    next unless content =~ /\A---\s*\n(.*?)\n---\s*\n/m
    fm = YAML.load($1) || {}
    next if fm['published'] == false
    Array(fm['tags']).each { |t| tag_counts[t.to_s] += 1 }
  end

  %w[Business Community Education Leadership Ruby IoT Real_Estate].each do |tag|
    yaml_count = tag_counts[tag] || 0
    slug = tag.downcase.gsub('_', '-')
    page_path = "tags/#{slug}/index.html"
    page_count = File.exist?(page_path) ? `grep -c "<li>" #{page_path} 2>/dev/null`.strip.to_i : 0
    status = yaml_count == page_count ? "OK" : "MISMATCH"
    puts "  #{tag.ljust(14)}  YAML: #{yaml_count.to_s.rjust(3)}  page: #{page_count.to_s.rjust(3)}  #{status}"
  end

  puts "\nTag pages updated in tags/"
end