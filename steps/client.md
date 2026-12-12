---
title:  To Issue With Authority
copy_code: 'client.emit_failure "Oops! The code lost its mind."'
answer_regex: "Oops"
ok_response: Nice job.
error_response: Try one of the other emit methods.
---

In the last example, you used the method `client.emit <message>`. Let's break down what that means.
  
`client` is an object that encapsulates the interface to the player's MUSH client. This is the app they use to play the game.

`emit` is just MUSH lingo for sending a line of text to the client. 
    
Angle brackets like `<message>` are how MUSHes refer to argument text.
  
There are several emit methods to send different kinds of messages.

* `emit` - Send basic text.
* `emit_success` - Send a green success message.
* `emit_failure` - Send a red failure message.
* `emit_ooc` - Send an "out of character" message. This includes an `<OOC>` tag in front, and helps players distinguish between things their _characters_ say (IC or in character) and things the _players_ say (OOC or out of character).

Give some of those a try. For example: 

`client.emit_failure "Oops! The code lost its mind."`

Click **Next** when you're ready to go to the next step.
  
<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  Nobody knows why emits are called "emits". It's just one of many MUSH terms rooted in long-lost tradition. The dictionary defines emitting as "to issue with authority", so that's as good a definition as any.
</div>
