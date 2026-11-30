module Jekyll
  class TagPageGenerator < Generator
    safe true
    priority :low

    def generate(site)
      return unless site.layouts.key?('tag')

      site.tags.each do |tag, posts|
        # Next two lines requested by Grok/RTH as we debug this script. 11/30/2026.
        puts "DEBUG tags: #{site.tags.keys.inspect}"
        puts "DEBUG Traction posts: #{site.tags['Traction']&.map(&:title).inspect}"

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