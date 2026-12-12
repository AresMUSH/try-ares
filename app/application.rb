require 'opal'
require 'native'
require 'object_ext'
require 'object_model'
require 'os_helper'
require 'screen'
require 'client'
require 'commands'
require 'example_cmds'
require 'ares_utils'
require 'try_ares'
require "promise"
require "browser/setup/full" 
require "browser/storage"

def client
  $client
end

$document.ready do
  engine = TryAres.new
  $client = Client.new(engine)  
  $client_monitor = ClientMonitor.new
  
  
  
  apollo = Character.create({ name: "Apollo" })
  starbuck = Character.create({ name: "Starbuck" })
  athena = Character.create({ name: "Athena" }) 
  
  apollo_client = Client.new
  apollo_client.char = apollo  
  starbuck_client = Client.new
  starbuck_client.char = starbuck
  athena_client = Client.new
  athena_client.char = athena
  
  $client_monitor.clients = [ apollo_client, starbuck_client, athena_client ]
  
end

#$window.on("dom:load") { setup }