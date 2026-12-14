---
title:  "Not My Type"
copy_code: |
  cmd = Command.new("pilot/callsign lee=apollo")
  handler = PilotCallsignCmd.new(client, cmd, enactor)
  handler.on_command
answer_regex: "callsign set to"
---
If you looked closely at the prior two pilot commands, you may have noticed it used some extra methods when parsing the arguments:

`titlecase_arg(args.arg1)`

`list_arg(cmd.args)`

Command arguments can take many forms: strings, numbers, lists, etc. The `CommandHandler` module has methods to help you parse them appropriately.

For example, `titlecase_arg` cleans up string arguments. 

## Try It!

Let's try the `PilotCallsignCmd` again:

```
cmd = Command.new("pilot/callsign    LEE =    apollo")
handler = PilotCallsignCmd.new(client, cmd, enactor)
handler.on_command
```

Notice how the input is kind of a mess, but the command output says: `Lee's callsign set to Apollo.` Capitalization fixed. No weird spacing. That's `titlecase_arg` in action.

A similar thing happens in our `CountPilotsCmd`. The pilot names are a string: `"pilots/count starbuck apollo boomer"`, but you can't count a string. The command first needs to convert that string to a list. That's what `list_arg` does.

<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  The <code>CommandHandler</code> module provides many other argument methods, like <code>integer_arg</code> and <code>downcase_arg</code> to clean up player input and make sure our arguments are the right data types.
</div>