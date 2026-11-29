require ::File.expand_path('../config/environment', __FILE__)
require 'rake'
require 'active_support'
require 'active_support/core_ext'
require 'fileutils'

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

desc "Build site, refresh committed tag pages, and show count comparison"
task :build do
  puts "Building site..."
  sh "bundle exec jekyll build"

  puts "Refreshing tags/ folder..."
  FileUtils.rm_rf("tags")
  FileUtils.cp_r("_site/tags", "tags")

  puts "\nCount comparison (front-matter vs generated pages):"
  %w[Business Community Education Leadership Ruby IoT Real_Estate].each do |tag|
    front_matter_count = `grep -l "#{tag}" _posts/* 2>/dev/null | wc -l`.strip.to_i
    page_path = "tags/#{tag.downcase.gsub('_', '-')}/index.html"
    page_count = File.exist?(page_path) ? `grep -c "<li>" #{page_path} 2>/dev/null`.strip.to_i : 0
    status = front_matter_count == page_count ? "OK" : "MISMATCH"
    puts "  #{tag.ljust(14)}  front-matter: #{front_matter_count.to_s.rjust(3)}  page: #{page_count.to_s.rjust(3)}  #{status}"
  end

  puts "\nTag pages updated in tags/"
end