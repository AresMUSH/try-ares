---
title:  "Top Gun"
copy_code: |
  enactor.update(pilot_callsign: "Husker")
  client.emit "Your name is #{enactor.name} and your callsign is #{enactor.pilot_callsign}."
answer_regex: "Husker"
---

Plugins can extend the built-in models with new fields, or create their own models. Our pilot roster plugin might define a field to save the pilot character's callsign.

<details>
  <summary>View the Character model code</summary>

<p class="info">Note: This model already exists in the sandbox, so you don't need to put it into the editor.</p>
<pre><code>
class Character
  attribute :pilot_callsign
end
</code></pre>
</details>

Attribute declarations on a model class are additive, allowing them to be spread across multiple files. In this way, each plugin can independently define whatever fields they need. In other words, adding `pilot_callsign` above doesn't impact `name` or any other fields that already exist on the Character model.

## Try It!

Let's update the callsign for the character executing the command, then read it back. To do this, we just call the `update` method on a model instance, passing `field_name: field_value`.

```
enactor.update(pilot_callsign: "Husker")
client.emit "Your name is #{enactor.name} and your callsign is #{enactor.pilot_callsign}."
````


<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  It's a good idea to prefix all your custom plugin database fields with the plugin name, to avoid potential collisions with other plugins.
</div>