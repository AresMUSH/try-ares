class Client
  def initialize(engine)
    @engine = engine
  end
  
  def emit(text)
    @engine.output=(text + "\n")
  end
end