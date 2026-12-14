---
title:  "It's Handled"
copy_code: |  
  handler = OnlineTimeCmd.new(client, Command.new("onlinetime"), enactor)
  handler.on_command
answer_regex: "You've been online"
---

It's rare to use the command parsing methods in isolation. Normally they're called from inside a **Command Handler** class. 

There is generally one command handler class for each MUSH command: `SceneStartCmd` to handle starting a scene, `MailSendCmd` to send a mail message, and so on.

The sandbox has an `OnlineTimeCmd` that shows how long our hypothetical player has been connected.

<details>
  <summary>View <code>OnlineTimeCmd</code> code</summary>
  <p class="info">Note: This command already exists in the sandbox; you don't need to put it into the editor.</p>
  
  <pre>
    <code>
class OnlineTimeCmd
  include CommandHandler

  def handle
    mins = (client.connected_secs / 60).round
    client.emit "You've been online for #{mins} minutes."
  end
end      
    </code>
  </pre>
  
</details>

## Try It!

Execute the command by running this code in the editor:

```
handler = OnlineTimeCmd.new(client, Command.new("onlinetime"), enactor)
handler.on_command
```

A couple things to notice in `OnlineTimeCmd`:

* We used `client.emit` before to _send_ data to the player's MUSH client, but the client object also contains other information about the client: IP address, connection time, etc.
* We called the method `on_command` rather than the `handle` one you see inside the class. This is all part of the magic provided by `include CommandHandler`, which we'll cover in more detail later.
