---
title:  "Authorization Required"
copy_code: |
  cmd = Command.new("pilot/team Sharon=blue")
  handler = PilotSquadronCmd.new(client, cmd, enactor)
  handler.on_command
answer_regex: "not allowed|squadron set|Adama"
---

We probably don't want _everyone_ to be able to change each others' callsign. That sounds like chaos.

When you write a command, you can add error checks to limit who's allowed to use it.

The `CommandHandler` module, by default, checks that a player is logged in. Other permission checks are up to us. Ares has a robust roles/permissions system to help. Characters get **Roles**, and roles have **Permissions**. Commands are normally locked to permissions. That way, multiple roles can share the same permissions.
 
Imagine our pilot system has a command to assign someone to a squadron. Only the squadron leader can do this, so we create a role named `squadron leader` and give it a permission named `assign_squadron`. Then, our command handler can check that someone has this permission.

<details>
  <summary>View the PilotSquadronCmd code</summary>
<p class="info">Note: This handler already exists in the sandbox, so you don't need to put it into the editor.</p>
<pre><code>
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
      client.emit "You are not allowed to do that."
      return
    end
    
    char = Character.named(self.name)
    if (char)
      char.update(pilot_squadron: self.squadron)
      client.emit "#{self.name}'s squadron set to #{self.squadron}."
    else
      client.emit_failure "#{self.name} not found."
    end
  end
end
</code></pre>
</details>

## Try It!

Give it a try. The test character assigned to the sandbox client doesn't have the right permissions, so they are denied:

```
cmd = Command.new("pilot/squadron Sharon=blue")
handler = PilotSquadronCmd.new(client, cmd, enactor)
handler.on_command
```

Assign them that role:

```
enactor.update(roles: [ "squadron_leader" ])
```

Now try the command again.


<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  Other common authorization checks are `enactor.is_admin?` for game administrators, or `enactor.is_approved?` to see if they've been through character generation successfully. Game administrators automatically have all permissions.
</div>