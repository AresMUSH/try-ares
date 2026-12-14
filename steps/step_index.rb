require "yaml"
require_relative "markdown"

# Allows explicit ordering of steps instead of doing it by name or metadata
class StepIndex

  def self.steps
    files = [
      "intro.md",
      "client.md",
      "commands.md",
      "args.md",
      "handlers.md",
      "dispatcher.md",
      "arg_parsing.md",
      "args_required.md",
      "arg_types.md",
      "database.md",
      "updates.md",
      "queries.md",
      "permissions.md",
      "helpers.md",
      "references.md",
      "next.md"      
    ]
    
    # Loads from the root directory, but everything is in steps
    files.map { |path| StepIndex.read_page(File.join("steps", path)) }
  end
  
  def self.read_page(path)
    text = File.read(path)
    if (match = text.match(/\A---\s*\n(.*?)\n---/m))
      meta = YAML.safe_load(match[1]) || {}
      body = MarkdownFormatter.to_html(match.post_match)
    else
      raise "Missing front matter in #{path}"
    end
    
    fields = meta || {}
    fields["slug"] =  File.basename(path, ".md")
    fields["body"] = body

    fields
  end
  
end
