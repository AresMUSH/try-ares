require 'opal'
require 'native'
require 'object_model'
require 'os_helper'
require 'screen'
require 'client'
require 'try_ares'
require 'user'
require "promise"
require "browser/setup/full" 

#$$.alert 'Hello World from Opal!'

puts "Wow, running opal!"

class Object
  def blank?
    self.to_s.empty?
  end
end

def client
  $client
end

$document.ready do
  engine = TryAres.new
  $client = Client.new(engine)  
end

#$window.on("dom:load") { setup }