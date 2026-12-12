class Client
  def initialize(engine)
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
    @engine.output=(text + "\n")
  end
end