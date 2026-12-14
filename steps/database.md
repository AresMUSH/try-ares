---
title:  "There are Twelve Models"
copy_code: 'client.emit "Client Name: #{client.char.name}"'
answer_regex: "Adama"
---

Most commands will need to read data from or save data to the database. Ares uses a database server called Redis, but you won’t interact with the database directly. Instead, you operate on the database through Ruby classes using a library named Ohm.

These database-controlling Ruby classes are called **Models**, and you can identify them by the fact that they inherit from `Ohm::Model`. 

Model classes define attributes that correspond to fields in the database. For example, the `Character` class defines a field called `name` to store the character's name.

<details>
  <summary>View the Character model code</summary>

<p class="info">Note: This model already exists in the sandbox, so you don't need to put it into the editor.</p>
<pre><code>
class Character &lt; Ohm::Model
  attribute :name
end
</code></pre>
</details>

When a player has logged in to their character, their character model can be accessed through the client object using `client.char` (char always means character in Ares).

This is done so often that there's actually a shortcut for it in the `CommandHandler` module: `enactor`.

## Try It!

Our test client is logged in to the character named "Adama" Let's try both versions:

`client.emit "Client Name: #{client.char.name}"`

`client.emit "Enactor Name: #{enactor.name}"`

<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  It is possible to connect to a MUSH and <i>not</i> be logged in. In such cases, both <code>client.character</code> and <code>enactor</code> will be nil. Watch out for that scenario in your command handlers.
</div>