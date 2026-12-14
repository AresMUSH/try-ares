---
title:  "Winning the Argument"
copy_code: |
  command = Command.new("pm Adama=Hello there!")
  args = command.parse_args(ArgParser.arg1_equals_arg2)
  args.arg1 || "Arg 1 was nil"
answer_regex: "Adama|Hello there!|was nil"
---

In that last example, you may have noticed that the args all ended up in one string:

`args: Adama=Test Message/Only a test.`

To properly handle the command, we need to parse out the different pieces: the recipient, the subject, and the message. This happens with almost every command, so Ares provides some utilities to help us out.

You can split up the args by passing a regex to the command's `parse_args` method.

## Try It!

Let's use the arg parser to separate the pieces of our args string. Run this in the editor:

```
command = Command.new("pm Adama=Hello there!")
args = command.parse_args(ArgParser.arg1_equals_arg2)
args.arg1 || "Arg 1 was nil"
```

Notice that once we parse the args, we can access them through `args.arg1` and `args.arg2`.

If the command didn't match the expected pattern, the individual args will be `nil`. Try running the sample again, but replace the pm command with something that _doesn't_ have an equals sign, like `profile Apollo`.


<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  There are pre-made regexes to cover a variety of common MUSH command patterns. The most common is <code>ArgParser.arg1_equals_arg2</code>, which matches a syntax like <code>command target=thing to do with that target.</code>
</div>
