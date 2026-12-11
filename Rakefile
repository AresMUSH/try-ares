# Rakefile
require 'opal'
require 'redcarpet'
require "opal-browser"   # only here
require_relative "steps/step_index"

desc "Build our app to build.js"
task :build do
  

  steps = StepIndex.steps

  steps_rb = <<~RUBY
    module Content
      STEPS = #{steps.inspect}
    end
  RUBY

  builder = Opal::Builder.new
  builder.append_paths ".", "app"
  builder.build("opal")
  builder.build("opal-parser")
  builder.build_str(steps_rb, "steps.rb")
  builder.build("application")
  File.binwrite("build.js", builder.to_s)
  
  
  #File.binwrite "build.js", Opal::Builder.build("application").to_s
end