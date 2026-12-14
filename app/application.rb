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

def enactor
  $client.char
end

$start_time = Time.now

$document.ready do
  engine = TryAres.new
  
  apollo = Character.create({ name: "Lee", roles: [ "squadron_leader" ] })
  starbuck = Character.create({ name: "Kara", roles: [ "squadron_leader" ] })
  athena = Character.create({ name: "Sharon" }) 
  adama = Character.create({ name: "Adama" })

  apollo_client = Client.new
  apollo_client.char = apollo  
  starbuck_client = Client.new
  starbuck_client.char = starbuck
  athena_client = Client.new
  athena_client.char = athena

  $client = Client.new(engine)  
  $client.char = adama

  $client_monitor = ClientMonitor.new
  $client_monitor.clients = [ apollo_client, starbuck_client, athena_client, $client ]
    
end

#$window.on("dom:load") { setup }