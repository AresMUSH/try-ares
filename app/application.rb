require 'opal'
require 'native'
require 'object_model'
require 'os_helper'
require 'client'
require 'try_ares'
require 'user'
require "promise"
require "browser/setup/full" 

#$$.alert 'Hello World from Opal!'

puts "Wow, running opal!"


def client
  $client
end

$document.ready do
  engine = TryAres.new
  $client = Client.new(engine)  
end

#$window.on("dom:load") { setup }