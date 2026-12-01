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

  puts "Writing tag pages..."
  require 'yaml'
  require 'fileutils'

  FileUtils.rm_rf("tags")
  FileUtils.mkdir_p("tags")

  tag_posts = Hash.new { |h, k| h[k] = [] }

  Dir.glob('_posts/**/*.{markdown,md}').each do |path|
    content = File.read(path)
    next unless content =~ /\A---\s*\n(.*?)\n---\s*\n/m
    fm = YAML.load($1) || {}
    next if fm['published'] == false
    title = fm['title'] || File.basename(path)
    date = fm['date']
    parsed_date = date.is_a?(Date) || date.is_a?(Time) ? date : (Date.parse(date.to_s) rescue Date.new(2000))
    url = "/blog/#{parsed_date.strftime('%Y/%m/%d')}/#{File.basename(path, '.*').sub(/^\d{4}-\d{2}-\d{2}-/, '')}/"
    Array(fm['tags']).each do |tag|
      tag_posts[tag.to_s] << { title: title, date: date, url: url }
    end
  end

  tag_posts.each do |tag, posts|
    slug = tag.downcase.gsub(/[^a-z0-9]+/, '-').gsub(/^-|-$/, '')
    dir = "tags/#{slug}"
    FileUtils.mkdir_p(dir)

    list = posts.sort_by { |p| 
      d = p[:date]
      d.is_a?(Date) || d.is_a?(Time) ? d : (Date.parse(d.to_s) rescue Date.new(2000))
    }.reverse.map do |post|
      %(<li><a href="#{post[:url]}">#{post[:title]}</a></li>)
    end.join("\n")

    html = <<~HTML
      <!DOCTYPE html>
      <html lang="en-us">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1">
        <title>#{tag} · RayHightower.com</title>
        <link rel="stylesheet" href="/public/css/app.css">
        <link rel="stylesheet" href="/fonts/font-awesome/css/all.min.css">
      </head>
      <body>
        <header class="site-header">
          <div class="header-inner">
            <a href="/" class="logo-link">
              <img src="/assets/images/RayHightower-logo.svg" alt="RayHightower.com" class="site-logo">
            </a>
            <button class="menu-toggle" aria-label="Toggle navigation" aria-expanded="false">☰</button>
            <nav class="main-nav" id="main-nav">
              <a href="/about/">About</a>
              <a href="/speaking/">Speaking</a>
              <a href="/books/">Books</a>
              <div class="nav-more">
                <span class="nav-more-toggle" aria-haspopup="true">More...</span>
                <div class="nav-more-menu">
                  <a href="/blog/">Blog</a>
                  <a href="/poetry/">Poetry</a>
                  <a href="/contact/">Contact</a>
                </div>
              </div>
              <a href="/search/"><i class="fa fa-search"></i> Search</a>
            </nav>
          </div>
        </header>
        <script>
          document.addEventListener('DOMContentLoaded', function () {
            const toggle = document.querySelector('.menu-toggle');
            const nav = document.getElementById('main-nav');
            if (toggle && nav) {
              toggle.addEventListener('click', function () {
                const isOpen = nav.classList.toggle('is-open');
                toggle.setAttribute('aria-expanded', isOpen);
                toggle.textContent = isOpen ? '✕' : '☰';
              });
            }
          });
        </script>
        <div class="page">
          <h1 class="page-title">#{tag}</h1>
          <ul class="tag-posts">
            #{list}
          </ul>
        </div>
        <footer class="site-footer">
          <div class="footer-socmed">
            <a href="https://x.com/rayhightower"><i class="fab fa-square-x-twitter"></i></a>
            <a href="https://linkedin.com/in/rayhightower"><i class="fab fa-square-linkedin"></i></a>
            <a href="https://youtube.com/@ROIClear"><i class="fab fa-square-youtube"></i></a>
            <a href="https://github.com/rayhightower"><i class="fab fa-square-github"></i></a>
          </div>
          <p>Copyright &copy; 2026 <a href="/">RayHightower.com</a></p>
        </footer>
      </body>
      </html>
    HTML

    File.write("#{dir}/index.html", html)
  end

  puts "\nTag pages written to tags/"
end