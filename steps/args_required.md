---
title:  "Missing Links"
copy_code: |
  cmd = Command.new("pilot/callsign")
  handler = PilotCallsignCmd.new(client, cmd, enactor)
  handler.on_command
answer_regex: "Command is missing arguments|callsign set to"
---

In the last example, we saw that the code threw an error if we were missing an expected command argument. That's not very user-friendly.

Fortunately, the `CommandHandler` module can help. We just need to define a `required_args` list in our handler class. Then, `CommandHandler` will make sure all the arg attributes are set.

The sandbox has a `PilotCallsignCmd` that illustrates this. The syntax is meant to be `pilot/callsign <name>=<callsign>`.

<details>
  <summary>View the PilotCallsignCmd code</summary>

<p class="info">Note: This command already exists in the sandbox, so you don't need to put it into the editor.</p>
<pre><code>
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
    # We're skipping the part where we actually SET the callsign for now.
    client.emit "#{self.name}'s callsign set to #{self.callsign}."
  end
end
</code></pre>
</details>

## Try It!

Let's see what happens when we use it without specifying the required arguments:

```
cmd = Command.new("pilot/callsign")
handler = PilotCallsignCmd.new(client, cmd, enactor)
handler.on_command
```

Instead of dying, the code emits a sensible error message.

Also try it with just one argument (`pilot/callsign lee`) and with both (`pilot/callsign lee=apollo`).
