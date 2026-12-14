# Example commands designed to work with the tutorials.

module ScenesPlugin
  def self.get_cmd_handler(cmd)
    case cmd.root
    when "scene"
      case cmd.switch
      when "start"
        return SceneStartCmd
      when "stop"
        return SceneStopCmd
      end
    end
    nil
  end
end

class OnlineTimeCmd
  include CommandHandler

  def handle
    mins = (client.connected_secs / 60).round
    client.emit "You've been online for #{mins} minutes."
  end
end     

class SceneStartCmd
  def handle
    client.emit "Handled by #{self.class.name}: Scene started."
  end
end

class SceneStopCmd
  def handle
    client.emit "Handled by #{self.class.name}: Scene stopped."
  end
end

class CountPilotsCmd
  include CommandHandler
  attr_accessor :pilots

  def parse_args
    self.pilots = list_arg(cmd.args)
  end
  
  def handle
    count = self.pilots.length    
    client.emit count == 1 ? "There is 1 pilot." : "There are #{count} pilots."
  end
end

class PilotCallsignCmd
  include CommandHandler
  attr_accessor :name, :callsign

  def parse_args
    args = cmd.parse_args(ArgParser.arg1_equals_arg2)
    self.name = titlecase_arg(args.arg1)
    self.callsign = titlecase_arg(args.arg2)
  end
  
  def required_args
    [ self.name, self.callsign ]
  end

  def handle
    char = Character.named(self.name)
    if (char)
      char.update(pilot_callsign: self.callsign)
      client.emit_success "#{self.name}'s callsign set to #{self.callsign}."
    else
      client.emit_failure "#{self.name} not found."
    end
  end
end

class PilotSquadronCmd
  include CommandHandler
  attr_accessor :name, :squadron

  def parse_args
    args = cmd.parse_args(ArgParser.arg1_equals_arg2)
    self.name = titlecase_arg(args.arg1)
    self.squadron = titlecase_arg(args.arg2)
  end
  
  def required_args
    [ self.name, self.squadron ]
  end

  def handle
    if (!enactor.has_permission?("assign_squadron"))
      client.emit_failure "You are not allowed to do that."
      return
    end
    
    char = Character.named(self.name)
    if (char)
      char.update(pilot_squadron: self.squadron)
      client.emit_success "#{self.name}'s squadron set to #{self.squadron}."
    else
      client.emit_failure "#{self.name} not found."
    end
  end
end

class WhoCmd
  include CommandHandler

  def handle
    chars = Global.client_monitor.logged_in_clients
    lines = chars.map { |c| "#{c.name}"}
    client.emit lines.join("\n")
  end
end 