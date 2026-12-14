---
title: Nothing But The Rain
copy_code: 'client.emit_success "Nothing but the rain."'
answer_regex: ".+"
---

In the last example, we used the method `client.emit <message>`. Let's break that down piece by piece.
  
`client` is an object that encapsulates the interface to the player's MUSH client. This is the app they use to play the game.

`emit` is just MUSH lingo for sending a line of text to the client. 
  
There are several emit methods to send different styles of messages.

* `emit` - Sends basic text.
* `emit_success` - Sends successful command output (green).
* `emit_failure` - Sends failed command output (red).
* `emit_ooc` - Sends "out of character" messages, which include an "OOC" tag in front. This is how players differentiate what _they_ say from what _their character_ says (blue).

## Try It!

Try the emit success variant by running this in the editor:

`client.emit_success "Nothing but the rain."`

Try some of the other emit variants as well.

Click **Next** when you're ready to go to the next step.
  
<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  Nobody seems to know why emits are called "emits". It's just one of many MUSH terms rooted in long-lost tradition.
</div>
