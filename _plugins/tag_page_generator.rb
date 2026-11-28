module Jekyll
  class TagPageGenerator < Generator
    safe true
    priority :low

    def generate(site)
      return unless site.layouts.key?('tag')

      site.tags.each do |tag, posts|
        next if tag.nil? || tag.empty?
        site.pages << TagPage.new(site, site.source, tag, posts)
      end
    end
  end

  class TagPage < Page
    def initialize(site, base, tag, posts)
      @site = site
      @base = base
      @dir  = File.join('tags', Utils.slugify(tag))
      @name = 'index.html'

      self.process(@name)
      self.read_yaml(File.join(base, '_layouts'), 'tag.html')
      self.data['tag']   = tag
      self.data['posts'] = posts
      self.data['title'] = tag
    end
  end
end
2. Layout used by the plugin: _layouts/tag.html
html
---
layout: page
---

<h1>{{ page.tag }}</h1>

<ul class="tag-posts">
{% for post in page.posts %}
  <li>
    <a href="{{ post.url }}">{{ post.title }}</a>
    <span class="tag-post-date">{{ post.date | date: "%d %b %Y" }}</span>
  </li>
{% endfor %}
</ul>
3. GitHub Actions workflow: .github/workflows/pages.yml
yaml
name: Build and deploy Jekyll site

on:
  push:
    branches: ["master"]
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

concurrency:
  group: "pages"
  cancel-in-progress: true

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Ruby
        uses: ruby/setup-ruby@v1
        with:
          ruby-version: '3.2'
          bundler-cache: true

      - name: Build with Jekyll
        run: bundle exec jekyll build

      - name: Upload artifact
        uses: actions/upload-pages-artifact@v3
        with:
          path: ./_site

  deploy:
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    runs-on: ubuntu-latest
    needs: build
    steps:
      - name: Deploy to GitHub Pages
        id: deployment
        uses: actions/deploy-pages@v4
After you add this workflow, go to Settings → Pages and change the source from “Deploy from a branch” to GitHub Actions.

4. Updated homepage section in index.html
Replace the tags section with this:

html
<section class="home-tags">
  <div class="container">
    <h2>Blog Categories. Feel free to choose a category that interests you.</h2>
    <div class="tag-cloud">
    {% capture tags %}
      {% for tag in site.tags %}
        {{ tag[0] }}
      {% endfor %}
    {% endcapture %}
    {% assign sortedtags = tags | split:' ' | sort %}

    {% for tag in sortedtags %}
      {% if tag != "" %}
        <a class="tag-cloud-item" href="/tags/{{ tag | slugify }}/">{{ tag }}</a>
      {% endif %}
    {% endfor %}
    </div>
  </div>
</section>
5. Update tags/index.markdown so it only lists links
markdown
---
layout: page
title: Blog Categories
---

<p>Feel free to choose a category that interests you.</p>

<div class="tag-cloud">
{% capture tags %}
  {% for tag in site.tags %}
    {{ tag[0] }}
  {% endfor %}
{% endcapture %}
{% assign sortedtags = tags | split:' ' | sort %}

{% for tag in sortedtags %}
  {% if tag != "" %}
    <a class="tag-cloud-item" href="/tags/{{ tag | slugify }}/">{{ tag }}</a>
  {% endif %}
{% endfor %}
</div>