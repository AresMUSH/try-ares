---
title:  "Counting Pilots"
copy_code: |
  cmd = Command.new("pilots/count starbuck apollo boomer")
  handler = CountPilotsCmd.new(client, cmd, enactor)
  handler.on_command
answer_regex: "There are \\d+ pilots."
---

Earlier, we breezed past that `include CommandHandler` line in our command handler class.

```
class OnlineTimeCmd
  include CommandHandler
  ...
end
```

It's time to revisit that. Ares provides a utility module named `CommandHandler` that provides helper methods common to virtually all command handlers.

One thing it does is streamline argument parsing. The pattern is:

1. Parse arguments in a separate method in the command handler class (`parse_args`).
2. Save them individually in class attributes.
3. Use the class attributes in the `handle` method.

For example, the sandbox has a `CountPilotsCmd` that will count how many names you give it. Notice how it parses `cmd.args` and places the resulting list in `self.pilots`.

<details>
  <summary>View the CountPilotsCmd code</summary>

<p class="info">Note: This command already exists in the sandbox, so you don't need to put it into the editor.</p>
<pre><code>
class CountPilotsCmd
  include CommandHandler
  attr_accessor :pilots

  def parse_args
    self.pilots = list_arg(cmd.args)
  end

  def handle
    client.emit "There are #{self.pilots.length} pilots."
  end
end
</code></pre>
</details>

## Try It!

Let's see what happens when we use the command handler:

```
cmd = Command.new("pilots/count starbuck apollo boomer")
handler = CountPilotsCmd.new(client, cmd, enactor)
handler.on_command
```

What if we add more pilots to the list? Or fewer? You can modify the string inside `Command.new` to try different versions.

What if we don't have any pilots on the list and just try to do `pilots` by itself? Oops, we get an error. We'll find out how to fix that issue next.

