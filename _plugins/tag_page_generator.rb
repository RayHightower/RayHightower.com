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

      # Write the list directly so we do not depend on the layout loop
      puts "DEBUG writing Traction: #{posts.map(&:title).inspect}" if tag == "Traction" # per Grok on 11/30/2026 at 10:03pm Phx time
      list = posts.map do |post|
        %(<li><a href="#{post.url}">#{post.title}</a> <span class="tag-post-date">#{post.date.strftime("%d %b %Y")}</span></li>)
      end.join("\n")

      self.content = %(<ul class="tag-posts">\n#{list}\n</ul>)
    end
  end
end