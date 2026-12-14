---
title:  "A Cylon By Any Other Name"
copy_code: |
  cmd = Command.new("pilot/callsign sharon=boomer")
  handler = PilotCallsignCmd.new(client, cmd, enactor)
  handler.on_command
answer_regex: "callsign set|not found"
---

In the last example, we just updated the callsign for the logged-in character. If you remember our pilot callsign command from earlier, though, it let you change someone _else's_ callsign. The syntax was: `pilot/callsign <name>=<callsign>`
  
Let's set aside for a moment the question of whether you should be allowed to do that, and focus instead on _how_.

<details>
  <summary>View the PilotCallsignCmd code</summary>

<p class="info">Note: This handler already exists in the sandbox, so you don't need to put it into the editor.</p>
<pre><code>
class PilotCallsignCmd
  # Argument parsing not shown for brevity

  def handle
    char = Character.named(self.name)
    if (char)
      char.update(pilot_callsign: self.callsign)
      client.emit "#{self.name}'s callsign set to #{self.callsign}."
    else
      client.emit_failure "#{self.name} not found."
    end
  end
end
</code></pre>
</details>

Here we're using the `Character.named` query method to find a character. This will either return the model instance, or nil. Once we have that, we can set the callsign and emit an appropriate message. If the character wasn't found, we emit an error.

## Try It!

Let's try it. Run the command in the editor:

```
cmd = Command.new("pilot/callsign sharon=boomer")
handler = PilotCallsignCmd.new(client, cmd, enactor)
handler.on_command
```

Try it again to set Sharon's callsign to Athena instead.

What happens if you look for a character name (e.g., Sheba) that isn't in the database?

<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  `Character.named` is the most common database query you'll need, but there are many others available. You can look up models by their unique identifiers (`Character[2]`), indexed fields (`Character.find(alias: "Bill").first`), and more.
</div>