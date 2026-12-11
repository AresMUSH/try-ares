class Screen
  def initialize
    @output_buffer = []
    
    @output = Editor.new(
     :output,
     lineNumbers: false,
     lineWrapping: true,
     mode: 'text',
     readOnly: true,
     styleSelectedText: false,
    )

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
  
  def editor_text
    @editor.value.strip
  end
  
  def scroll_to_top
    $window.scroll.to(x: 0, y: 0)
  end

  def set_editor(text)
    @editor.value = text
  end
  
  def reset_output(text)
    @output_buffer = text == "" ? [] : [text]
    @output.value = text
  end
  
  def mark_error(from_line)
    @output.mark_error(from_line, count_lines)
  end
  
  def mark_ok(from_line)
    @output.mark_ok(from_line, count_lines)
  end
  
  
  # Count the number of lines AND \n's in the output
  def count_lines
    linecount = 0

    @output_buffer.each do |line|
      linecount += line.scan(/\n/).count
    end

    linecount - 1
  end

  def print_to_output(str, term = "\n")
    return if !str
    @output_buffer << str.to_s + term
    @output.value = @output_buffer.join
  end
  
  def output_value
    @output.value
  end
    
    
  def last_line_of_output
    @output_buffer.join.rstrip.lines.last
  end
  
end
