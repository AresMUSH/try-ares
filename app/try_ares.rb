require 'editor'

# Credit: Adapted from TryRuby
class TryAres
    
  def initialize
    @current_step = nil
    @loaded = false
    @step_index = 0
  
    @steps = Content::STEPS

    @screen = Screen.new
            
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
    
    create_step_select
    
    update_screen
  end
  
  def create_step_select
    select_control = $document.at_css("#step-select")

    @steps.map { |s| s["title"] }.each_with_index do |title, i|
      option = $document.create_element("option")
      option[:value] = i      
      option.text = title
      select_control << option
    end  
  end
  
  def current_step
    step = @steps[@step_index]
    raise "Step #{@step_index} not found!" if !step
    step
  end
  
  def move_step(move_by)
    @step_index = (@step_index + move_by).clamp(0, @steps.length - 1)
    update_screen
  end
  
  def handle_copy
    copy_code = current_step["copy_code"]
    if (copy_code)
      @screen.set_editor(copy_code)
    end    
  end
  
  def handle_run
    @screen.reset_output("")
    source = @screen.editor_text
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
    @screen.scroll_to_top
    $document.at_css("#step-title").inner_html = current_title
    $document.at_css('#step-content').inner_html = current_step["body"]

    $document.at_css("#step-select").value  = @step_index.to_s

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
      puts "ERROR: #{err}"
      from_line = @screen.count_lines
      @screen.print_to_output err
      @screen.mark_error(from_line)
      show_result(nil)
    end
  end

  def show_result(result)
    
    # Opal should have already printed the result, but in case it didn't...
    if (!@screen.output_value && !result.blank?)
      @screen.print_to_output(result)
    end

    # Do not check the answer if there is no regexp matcher
    expected_answer = current_step["answer_regex"]
    
    value_to_check = @screen.last_line_of_output
    if !value_to_check.blank?
      @screen.print_to_output("\n")
      from_line = @screen.count_lines

      if value_to_check.match(expected_answer)
        @screen.print_to_output(current_step["ok_response"])
        @screen.mark_ok(from_line)
      else
        @screen.print_to_output(current_step["error_response"])
        @screen.mark_error(from_line)
      end
    end
  end

  def output=(text)
    @screen.print_to_output(text)
  end
  
end

