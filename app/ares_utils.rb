# Adapted from AresMUSH code to work with Opal.

class LoginNotice < ObjectModel
  attribute :message
  attribute :notification_type
  
  reference :character, "Character"  
end

class Character < ObjectModel
  attribute :name
  attribute :alias
  attribute :pilot_callsign
  attribute :pilot_squadron
  attribute :roles
  
  collection :login_notices, "LoginNotice"
  
  index :name
  index :alias
  
  def self.named(str)
    return [] if !str
    Character.all.select { |c| (c.name.upcase == str.upcase) || (c.alias && (c.alias.upcase == str.upcase)) }.first
  end
  
  def to_s
    "Character \##{self.id}: #{self.name}"
  end
  
  def has_permission?(permission)
    # Simulated - not in DB
    roles_config = { 
      "squadron_leader" => [ "assign_squadron" ]
    }

    permissions = []
    (self.roles || []).each do |role|
      permissions = permissions.concat(roles_config[role] || [])
    end
    permissions.include?(permission)
  end
end

module Global
  def self.client_monitor
    $client_monitor
  end
end

class ClientMonitor
  attr_accessor :clients
  
  def initialize
    @clients = []
  end
  
  def logged_in_clients
    @clients
  end
    
  def find_game_client(char)
    find_game_client_by_name(char.name)
  end
  
  def find_game_client_by_name(name)
    @clients.select { |c| c.char && (c.char.name == name) }
  end
end

class Who
  def self.online_chars
    Character.all
  end
end

module CommandHandler
  def client
    $client
  end
end


module Login
  def self.notify(char, notification_type, message)
    LoginNotice.create({ character: char, notification_type: notification_type, message: message })
  end
end