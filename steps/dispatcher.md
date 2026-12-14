---
title:  "Hello, Operator"
copy_code: |
  handler = ScenesPlugin.get_cmd_handler(Command.new "scene/start")
  handler ? handler.new.handle : "Not handled"
answer_regex: "Handled"
---

In the last step, we called the command handler ourselves using `handler.on_command`. Normally, this is done by the **Dispatcher**.

To understand how the dispatcher works, we must first understand that Ares consists of more than a dozen different **Plugins**, each managing a set of features. The mail plugin handles the in-game mail system, the scenes plugin handles scene management, etc.

It's the dispatcher's job to route incoming commands. It calls a `get_cmd_handler` method on each plugin. The plugin responds either with a command handler class (if it wants the command) or nil (if it doesn't). 

This sandbox has a simulated `get_cmd_handler` for the scenes plugin. This is what the method looks like:

<details>
  <summary>View <code>get_cmd_handler</code> code</summary>
  <p class="info">Note: This command already exists in the sandbox, so you don't need to put it into the editor.</p>
  
  <pre>
    <code>
def get_cmd_handler(cmd)
  case cmd.root
  when "scene"
    case cmd.switch
    when "start"
      return SceneStartCmd
    when "stop"
      return SceneStopCmd
    end
  end
  nil
end
    </code>
  </pre>
  
</details>

## Try It!

See how the `get_cmd_handler` works by giving it a command. Run this in the editor:

```
handler = ScenesPlugin.get_cmd_handler(Command.new "scene/start")
handler ? handler.new.handle : "Not handled"
```

Try changing the command inside `Command.new` and see which ones are handled and which aren't. What happens if you do a scene switch that isn't listed, like `scene/invite`? What happens if you use a different root entirely, like `pm Kara=Hello`?


<div class="note">
  <i class="fa-solid fa-shield-halved"></i>
  Plugins are so named because games can add, replace, or even (in some cases) remove them to customize the code on your game. For example, instead of the built-in mail system, you could replace it with your own.
</div>