# backtick_javascript: true
require 'editor'

# Credit: Adapted from TryRuby
class TryAres
  STEP_STORAGE_KEY = "tryares_step"
  
  def initialize
    @current_step = nil
    @loaded = false
  
    @steps = Content::STEPS
    @step_index = (get_from_storage(STEP_STORAGE_KEY) || "0").to_i

    puts "Loading step #{@step_index}"
    @screen = Screen.new
            
    $document.on :keydown, '#editor' do |e|
      if ((e.ctrl? && !OSHelper.ios?) || ((OSHelper.macos? || OSHelper.ios?) && e.meta?)) && e.key == "Enter"
        e.prevent
        handle_run
      end
    end

    $document.on(:click, '#btn_run') { handle_run }
    $document.on(:click, '#btn_copy') { handle_copy }
    $document.on(:click, '#btn_reset') { handle_reset }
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
    
    select_control.on(:change) do
      set_step(select_control.value.to_i)
    end
    
  end
  
  def current_step
    step = @steps[@step_index]
    raise "Step #{@step_index} not found!" if !step
    step
  end
  
  def move_step(move_by)
    new_step = (@step_index + move_by).clamp(0, @steps.length - 1)
    set_step(new_step)
  end
    
  def set_step(step)
    @step_index = step
    @screen.reset
    save_to_storage(STEP_STORAGE_KEY, @step_index)
    update_screen
  end
  
  def handle_reset
    @screen.reset 
  end

  def handle_copy
    copy_code = current_step["copy_code"]
    if (copy_code)
      @screen.set_editor(copy_code)
    end    
  end
  
  def handle_run
    @screen.reset_output
    @screen.set_status("")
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
      
      # Clear out our expected test classes to reset them between trials
      # TBD this wasn't working
      # PilotsCmd
      #Object.send(:remove_const, :WhoCmd)
      
      #result = Opal.eval(source)
      result = `Opal.eval(#{source})`
      show_result(result)
    rescue Exception => err
      puts "ERROR: #{err}"
      @screen.set_status "The code encountered an error.<br>Check for stray/missing quotes and parens, and remember Ruby method names are case-sensitive.<br>Code error: #{err}", "error"
      show_result(nil)
    end
  end

  def show_result(result)
    
    # Opal should have already printed the result, but in case it didn't...
    if (!@screen.has_output? && !result.blank?)
      @screen.print_to_output(result)
    end

    # Do not check the answer if there is no regexp matcher
    expected_answer = current_step["answer_regex"]    
    value_to_check = @screen.last_line_of_output
    
    if !value_to_check.blank? && !expected_answer.blank?
      regex = Regexp.new(expected_answer, Regexp::IGNORECASE)
      if value_to_check.match(regex)
        @screen.set_status current_step["ok_response"] || "Nice job!", "ok"
      else
        @screen.set_status current_step["error_response"] || "Not quite. Try again?", "not-ok"
      end
    end
  end

  def output=(text)
    @screen.print_to_output(text)
  end
  
  def get_from_storage(key)
    $window.storage[key]
  end

  def save_to_storage(key, value)
    $window.storage[key] = "#{value}"
  end
end

