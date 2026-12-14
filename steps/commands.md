---
title:  "Cracking the Code"
copy_code: 'Command.new "mail Adama=Test Message/Only a test."'
answer_regex: "args:"
---

We've covered how to send messages to the player. Now let's look at the other direction.

Players send text to the game one line at a time. Each line is considered a **Command**.

MUSH command text looks like this:  `channel/join chat` (joins the "chat" channel)

A command has several components:

* The **root** identifies the general family of commands. For example, all channel-related commands have the root `channel`.
* The **switch** describes the specific command within a family, so you might have `channel/join`, `channel/leave`, `channel/mute`, etc. Sometimes it's also used for options: `roll/private` isn't a separate command, it just enables the private option.
* The **arguments** (or args) give additional options/input, like the name of the channel to join.

All commands have a root, but the other pieces are optional. The `Command` class helps us split the player input into the necessary pieces.

## Try It!

Try this in the editor window to parse a command object. It will show the different command components.

`Command.new "mail Adama=Test Message/Only a test.`

You can also try other command variants and compare them to the other variant. Notice which components are present and which are not in each version.

* `Command.new "who"` - Lists online players.
* `Command.new "profile Kara"`  - Views a character profile.
* `Command.new "scene/start"` - Starts a new scene.


<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  Historically, MUSH commands had a prefix (+, &, @), like @help, or +profile. AresMUSH ignores all such prefixes when considering the command root, so it doesn't matter if you type help, @help, or +help. It's all the same root (help) to Ares.
</div>