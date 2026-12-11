require 'opal'
require 'native'
require 'object_model'
require 'helper'
require 'try_ares'
require 'user'
require "promise"
require "browser/setup/full" 

#$$.alert 'Hello World from Opal!'

puts "Wow, running opal!"


$window.on("dom:load") { TryAres.new }
