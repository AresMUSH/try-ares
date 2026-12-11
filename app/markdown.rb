class MarkdownFormatter

  def to_html(markdown)
    options = {
      tables: true,
      no_intra_emphasis: true,
      autolink: true,
      fenced_code_blocks: true,
      strikethrough: true
      hard_wrap: true, 
      autolink: true, 
      safe_links_only: true,
    }        
        
    engine = Redcarpet::Markdown.new(Redcarpet::Render::HTML, options)
    engine.render(markdown)
  end  
end