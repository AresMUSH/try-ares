---
title:  "Welcome, friend!"
copy_code: 'client.emit "Welcome, friend!"'
answer_regex: "Welcome, friend!"
ok_response: Nice job.
error_response: Not quite. Make sure you have the quotes around the welcome text.
---

Want to learn to code for AresMUSH, the next-gen server for MUSH games? This interactive tutorial will show you the basics.

What's a MUSH? It's a niche kind of online text-based multiplayer role-playing gaming that dates back to the early days of the internet. Check out the <a href="https://aresmush.com/mush-101/game-of-words.html" target="_blank"> MUSH 101</a> tutorial if you want to learn more.

Here's how a MUSH works:

1. A player types a command, like `who` to see which other players are online.
2. The command goes to the game server, which determines the output.
3. The output (i.e., a list of players) is sent back to the player.

In each step of the tutorial, you'll write some game server code in the **Editor**, then click the **Run** button. The output will appear in the **Output** window, showing you what the player sees.

Let's try it!

1. Type `client.emit "Welcome, friend!"` in the editor.<br/>(or click the **Copy** button for a shortcut.)
2. Click **Run**. 
3. Click **Next** when you're ready to advance.

<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  The AresMUSH game server code is written in Ruby. It's okay if you aren't a Ruby expert, you can still do this tutorial. If you prefer, you can learn some Ruby first in the <a href="https://try.ruby-lang.org/" target="_blank">Try Ruby</a> tutorial, which inspired this one.
</div>