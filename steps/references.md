---
title:  "Crossing References"
copy_code: |
  char = Character.named("Kara")
  notification = Login.notify(char, :achievement, "Test notification 1")  
  client.emit notification.id
answer_regex: "\\d"
---

In the Ares database, models can be related to each other. We saw this in the previous step: each notification has a **Reference** to a character model, and the character has a **Collection** of notifications.

<details>
  <summary>View the model code</summary>
<p class="info">Note: These models already exist in the sandbox, so you don't need to put this code into the editor.</p>
<pre><code>
class LoginNotice < Ohm::Model  
  reference :character, "AresMUSH::Character"  
end


class Character < Ohm::Model
  collection :login_notices, "AresMUSH::LoginNotice"
end
</code></pre>
</details>

## Try It!

First, let's create a notification:

```
char = Character.named("Kara")
notification = Login.notify(char, :achievement, "Test notification 1")
client.emit "Notification created for character #{char.id}."
```

Next, let's view Kara's notifications. There may be one from the previous step as well.

```
char = Character.named("Kara")
client.emit char.login_notices.map { |n| "##{n.id} - #{n.message}" }.join("\n")

```

Examining one of those notifications shows us the character reference link back to Kara's character ID.

```
char = Character.named("Kara")
notice = char.login_notices.first
client.emit notice.inspect
```


<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  Database identifiers are unique within a given model type. In other words, there's a Character with ID 1, but there's also a LoginNotice with ID 1 (no relation).
</div>