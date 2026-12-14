---
title:  "You've Got Mail"
copy_code: |
  char = Character.named("Kara")
  notification = Login.notify(char, :achievement, "New achievement: Decked a superior officer.")
  client.emit notification.id
answer_regex: "\\d+|New achievement"
---

We've learned that the `emit` method lets you send a message to a player who's logged in, but sometimes you also need to send messages when they're offline. Ares' in-game mail system is typically used for player-to-player communication and not system messages. For system messages, we use **Notifications**.


## Try It!

Let's imagine Kara is offline, and we need to send her a notification that she's earned an achievement:

```
char = Character.named("Kara")
notification = Login.notify(char, :achievement, "New achievement: Decked a superior officer.")
client.emit notification.id
```

Next time Kara logs in, she'll see that she has a new notification. We can see it now using the character model:

```
char = Character.named("Kara")
client.emit char.login_notices.map { |n| n.message }.join("\n")

```

<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  <code>Login.notify</code> is just one of many interface methods that allow the plugins to communicate with each other. The scenes plugin provides an interface to add a message to a scene, the mail plugin provides an interface to send mail, and so on.
</div>