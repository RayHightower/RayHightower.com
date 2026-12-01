module Jekyll
  class TagPageGenerator < Generator
    safe true
    priority :low

    def generate(site)
      puts "PLUGIN LOADED - generating tags" # Debug line added per Grok on 11/30/2026 at 10:47pm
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
      self.data = {}

      list = posts.map do |post|
      begin
        %(<li><a href="#{post.url}">#{post.title}</a> <span class="tag-post-date">#{post.date.strftime("%d %b %Y")}</span></li>)
      rescue => e
        puts "ERROR on #{post.title rescue 'unknown'}: #{e.message}"
        %(<li>ERROR: #{e.message}</li>)
      end
      end.join("\n")


      html = <<~HTML
        <!DOCTYPE html>
        <html lang="en-us">
        <head>
          <meta charset="utf-8">
          <title>#{tag} · RayHightower.com</title>
          <link rel="stylesheet" href="/public/css/app.css">
        </head>
        <body>
          <header class="site-header">
            <div class="header-inner">
              <a href="/" class="logo-link">
                <img src="/assets/images/RayHightower-logo.svg" alt="RayHightower.com" class="site-logo">
              </a>
            </div>
          </header>
          <div class="page">
            <h1 class="page-title">#{tag}</h1>
            <ul class="tag-posts">
              #{list}
            </ul>
          </div>
          <footer class="site-footer">
            <p>Copyright &copy; 2026 <a href="/">RayHightower.com</a></p>
          </footer>
        </body>
        </html>
      HTML

      self.content = html
      self.data['layout'] = nil
    end
  end
end