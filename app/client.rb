# Adapted from AresMUSH code to work with Opal.

class Client
  attr_accessor :char
  
  def initialize(engine = nil)
    @engine = engine
  end
  
  def emit(text)
    send_text(text)
  end
  
  def emit_success(text)
    send_text("<span class='ansi-success'>#{text}</span>")
  end
  
  def emit_failure(text)
    send_text("<span class='ansi-failure'>#{text}</span>")
  end
  
  def emit_ooc(text)
    send_text("<span class='ansi-ooc'>&lt;OOC&gt; #{text}</span>")
  end
  
  def send_text(text)
    if (@engine)
      @engine.output=((text || "").gsub("\n", "<br>"))
    end
  end
  
  def connected_secs
    Time.now - ($start_time || Time.now)
  end
  
  def name
    self.char ? self.char.name : "Anonymous"
  end
  
  def logged_in?
    true    
  end

end