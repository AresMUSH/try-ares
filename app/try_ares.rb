require 'editor'

# Credit: Adapted from TryRuby
class TryAres
    
  def initialize
    @output_buffer = []
    @current_step = nil
    @loaded = false
    @step_index = 0
  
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

    @steps = Content::STEPS
        
    $document.on :keydown, '#editor' do |e|
      if ((e.ctrl? && !OSHelper.ios?) || ((OSHelper.macos? || OSHelper.ios?) && e.meta?)) && e.key == "Enter"
        e.prevent
        handle_run
      end
    end

    $document.on(:click, '#btn_run') { handle_run }
    $document.on(:click, '#btn_copy') { handle_copy }
    $document.on(:click, '#btn_next') { handle_next }
    $document.on(:click, '#btn_back') { handle_back }
    
    update_screen
  end
  
  def current_step
    step = @steps[@step_index]
    raise "Step #{@step_index} not found!" if !step
    step
  end
  
  def scroll_to_top
    $window.scroll.to(x: 0, y: 0)
  end

  def move_step(move_by)
    @step_index = (@step_index + move_by).clamp(0, @steps.length - 1)
    update_screen
  end
  
  def handle_copy
    copy_code = current_step["copy_code"]
    if (copy_code)
      @editor.value = copy_code
      @editor.focus
    end    
  end
  
  def handle_run
    return unless @output

    @output_buffer = []
    @output.value = ''
    @editor.focus
    source = @editor.value.strip
    return unless source

    eval_code source
  end

  def handle_next
    move_step(1)
  end

  def handle_back
    move_step(-1)
  end
  
  def update_screen
    current_title = current_step["title"]
    puts "Loading #{current_title}"
    
    @updating = true
    scroll_to_top
    $document.at_css("#step-title").inner_html = current_title
    $document.at_css('#step-content').inner_html = current_step["body"]

    $document.at_css("#step-select").value  = current_title

    # Disable the buttons that have no step to go to
    $document.at_css('#btn_back').disabled = (@step_index == 0)
    $document.at_css('#btn_next').disabled = (@step_index == @steps.length - 1)    

    @updating = false
  end

  # Run the user's Ruby code
  def eval_code(source)
    begin
      result = Opal.eval(source)
      show_result(result)
    rescue Exception => err
      from = count_lines
      print_to_output err
      @output.mark_error(from, count_lines)
      show_result(nil)
    end
  end

  def show_result(result)
    print_to_output(result) if @output_buffer.length == 0 && result && !result.empty?

    # Do not check the answer if there is no regexp matcher
    expected_answer = current_step["answer_regex"]
    
    if current_step && 
      # Only check the last line of output
      value_to_check = @output_buffer.join.rstrip.lines.last

      print_to_output("\n")
      from = count_lines

      if value_to_check && !value_to_check.empty? && value_to_check.match(expected_answer)
        print_to_output(current_step["ok_response"])
        @output.mark_ok(from, count_lines)
      else
        print_to_output(current_step["error_response"])
        @output.mark_error(from, count_lines)
      end
    end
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

  def output=(text)
    @output.value = text
  end
    
end

