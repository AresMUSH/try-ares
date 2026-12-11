require 'editor'

# Credit: Inspired by TryRuby
class TryAres
    
  def initialize
    @output_buffer = []
    @current_step = nil
    @loaded = false
    @step_index = 0
  
    @output = Editor.new(
     :output,
     lineNumbers: false,
     mode: 'text',
     readOnly: true,
     styleSelectedText: false,
    )

    @editor = Editor.new(
     :editor,
     lineNumbers: false,
     mode: 'ruby',
     tabMode: 'shift',
     tabSize: 2,
     theme: 'tomorrow-night-eighties',
    )

    @steps = Content::STEPS
    
    $document.on(:click, '#btn_run') { handle_run }

    #If hold down the control and the Enter key goes down, run
    $document.on :keydown, '#editor' do |e|
      if ((e.ctrl? && !Helper.ios?) || ((Helper.macos? || Helper.ios?) && e.meta?)) && e.key == "Enter"
        e.prevent
        do_run
      end
    end

    $document.on(:click, '#btn_next') { handle_next }
    $document.on(:click, '#btn_back') { handle_back }    
    
    Content::STEPS.each do |page|
      next if page["meta"]["draft"]
      puts page["meta"]["title"]
    end
    
    update_screen
  end
  
  def scroll_to_top
    $window.scroll.to(x: 0, y: 0)
  end

  def move_step(move_by)
    @step_index = (@step_index + move_by).clamp(0, @steps.length - 1)
    update_screen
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
    current_step = @steps[@step_index]
    if !current_step
      puts "Step #{@step_index} not found!"
      return
    end

    current_title = current_step["meta"]["title"]
    puts "Loading #{current_title}"
    
    @updating = true
    scroll_to_top
    $document.at_css("#step-title").inner_html = current_title
    $document.at_css('#step-content').inner_html = current_step["body"]

    $document.at_css("#step-select").value  = current_title

    # Disable the buttons that have no step to go to
    $document.at_css('#btn_back').disabled = (@step_index == 0)
    $document.at_css('#btn_next').disabled = (@step_index == @steps.length - 1)    

    @editor.focus if @editor
    @updating = false
  end

    # Run the user's Ruby code
    # Code has already been compiled into js
    def eval_code(source)
      begin
        Opal.eval(source) do |retval|
          show_result(retval)
        end
      rescue Exception => err
        print_to_output(err)
        show_result(nil)
      end
    end

    def show_result(retval)
      print_to_output(retval) if @output_buffer.length == 0 && retval && !retval.empty?

      # Do not check the answer if there is no regexp matcher
      if @current_step && @current_step.answer
        # Get last line of output
        value_to_check = @output_buffer.join.rstrip.lines.last

        # Check if output matches the defined answer regexp
        # and print status message
        print_to_output("\n")
        from = count_lines

        if value_to_check && !value_to_check.empty? && value_to_check.match(@current_step.answer)
          @current_step.ok.each do |line|
            print_to_output(line)
          end
          @output.mark_ok(from, count_lines)
        else
          @current_step.error.each do |line|
            print_to_output(line)
          end
          @output.mark_error(from, count_lines)
        end
      end
    end


    def print_to_output(str, term = "\n")
      @output_buffer << str.to_s + term
      @output.value = @output_buffer.join
    end

    def output=(text)
      @output.value = text
    end
    
end

