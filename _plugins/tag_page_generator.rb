module Jekyll
  class TagPageGenerator < Generator
    safe true
    priority :low

    def generate(site)
      puts "PLUGIN LOADED - generating tags"

      FileUtils.mkdir_p(File.join(site.dest, 'tags'))

      site.tags.each do |tag, posts|
        next if tag.nil? || tag.empty?

        slug = Utils.slugify(tag)
        dir = File.join(site.dest, 'tags', slug)
        FileUtils.mkdir_p(dir)

        list = posts.map do |post|
          title = post.data['title']
          date  = post.data['date']
          url   = post.url   # this one is a real method, so no deprecation

          %(<li><a href="#{url}">#{title}</a> <span class="tag-post-date">#{date.strftime("%d %b %Y")}</span></li>)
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
            <div class="page">
              <h1 class="page-title">#{tag}</h1>
              <ul class="tag-posts">
                #{list}
              </ul>
            </div>
          </body>
          </html>
        HTML

        puts "WRITING #{dir}/index.html with #{posts.size} posts" if tag == "Traction"
        puts "HTML length: #{html.length}" if tag == "Traction"
        File.write(File.join(dir, 'index.html'), html)
      end
    end
  end
end