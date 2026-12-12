---
title:  Send By Another Name
copy_code: 'client.emit_failure "Oops! The code lost its mind."'
answer_regex: "Oops"
ok_response: Nice job.
error_response: Try one of the other emit methods.
---

In the last example, we used the method `client.emit <message>`. Let's break down what that means.
  
`client` is an object that encapsulates the interface to the player's MUSH client. This is the app they use to play the game.

`emit` is just MUSH lingo for sending a line of text to the client. 
    
Angle brackets like `<message>` are how MUSHes refer to argument text.
  
There are several emit methods to send different kinds of messages.

* `emit` - Sends basic text.
* `emit_success` - For successful command output.
* `emit_failure` - For failed command output.
* `emit_ooc` - For "out of character" messages, which include an "OOC" tag in front. This is how players differentiate what _they_ say from what _their character_ says.

Give some of those a try. For example: 

`client.emit_failure "Oops! The code lost its mind."`

Click **Next** when you're ready to go to the next step.
  
<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  Nobody knows why emits are called "emits". It's just one of many MUSH terms rooted in long-lost tradition.
</div>
