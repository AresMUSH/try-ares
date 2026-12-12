class Screen
  def initialize
    @output_buffer = []
    
    @editor = Editor.new(
     :editor,
     lineNumbers: false,
     lineWrapping: true,
     mode: 'ruby',
     tabMode: 'shift',
     tabSize: 2,
     theme: 'tomorrow-night-eighties',
    )
    
  end
  
  def reset
    set_editor("")
    reset_output
    set_status("")
  end
    
  def editor_text
    @editor.value.strip
  end
  
  def scroll_to_top
    $window.scroll.to(x: 0, y: 0)
  end

  def set_editor(text)
    @editor.value = text
  end
  
  def reset_output
    @output_buffer = []
    refresh_output
  end
    
  def print_to_output(str)
    return if !str
    @output_buffer = @output_buffer.concat(str.to_s.split("\n"))
    refresh_output
  end
  
  def refresh_output
    $document.at_css("#output").inner_html = @output_buffer.join("<br/>")
  end
  
  def has_output?
    @output_buffer.length > 0
  end    
    
  def last_line_of_output
    @output_buffer[-1]
  end
  
  def set_status_ok(str)
    set_status "<div class='status-ok'>#{str}</div>"
  end

  def set_status_error(str)
    set_status "<div class='status-error'>#{str}</div>"
  end
  
  def set_status(str)
    $document.at_css("#status").inner_html = str;
  end
  
end
