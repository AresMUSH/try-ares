# Adapted from AresMUSH code to work with Opal.

class ArgParser
    
  def self.parse(regex, args)
    match = regex.match(args)
    !match ? HashReader.new({}) : HashReader.new(match.named_captures)
  end
  
  def self.arg1_slash_arg2
    /(?<arg1>[^\/]+)\/(?<arg2>.+)/
  end

  def self.arg1_equals_arg2
    /(?<arg1>[^\=]+)\=(?<arg2>.+)/
  end
  
  def self.arg1_equals_optional_arg2
    /(?<arg1>[^\=]+)\=?(?<arg2>.+)?/
  end
  
  def self.arg1_slash_optional_arg2
    /(?<arg1>[^\/]+)\/?(?<arg2>.+)?/
  end
  
  def self.arg1_equals_arg2_slash_arg3
    /(?<arg1>[^\=]+)\=(?<arg2>[^\/]+)\/(?<arg3>.+)/
  end

  def self.arg1_slash_arg2_equals_arg3
    /(?<arg1>[^\/]+)\/(?<arg2>[^\/]+)\=(?<arg3>.+)/
  end
  
  def self.arg1_equals_arg2_slash_optional_arg3
    /(?<arg1>[^\=]+)\=(?<arg2>[^\/]+)\/?(?<arg3>.+)?/
  end
  
  # command <arg1>
  # command <arg1>/<arg3>
  # command <arg1>=<arg2>
  # command <arg1>=<arg2>/<arg3>
  def self.flexible_args
    /(?<arg1>[^\(=|\/)]+)\=?(?<arg2>[^\/]+)?\/?(?<arg3>.+)?/
  end
  
end

class HashReader
  def initialize(hash)
    @hash = hash
    klass = class << self; self; end
    hash.keys.each do |k|
      if (@hash[k].is_a?(Hash))
        klass.send(:define_method, k) { HashReader.new(@hash[k]) }
      else
        klass.send(:define_method, k) { @hash[k] }
      end
    end
  end
  
  def to_s
    !raw_hash ? "" : raw_hash.to_s
  end
  
  def raw_hash
    @hash
  end
  
  def method_missing(method, *args, &block)
   return nil
  end
end

module CommandHandler
  
  attr_accessor :client, :cmd, :enactor

  def initialize(client, cmd, enactor)
    @client = client
    @cmd = cmd
    @enactor = enactor
  end
  
  # This defines basic processing suitable for many commands.  You can override this 
  # method entirely if you need advanced processing, or just override the helper methods
  # as needed.  See the documentation on parse_args, check and handle for more info.
  def on_command
    log_command
    parse_args
    
    error = error_check
           
    if (error)
      client.emit_failure(error)
      return
    end
    handle
  end
  
  # Override this to perform any advanced argument processing.  For example, if your 
  # command is in the form foo/bar arg1=arg2, you can split up arg1 and arg2 by 
  # doing:
  #    def parse_args
  #       args = cmd.parse_args(ArgParser.arg1_equals_arg2)
  #       self.arg1 = args.arg1
  #       self.arg2 = args.arg2
  #    end
  # A variety of common parsing strings are defined in ArgParser, and you can make your own.
  def parse_args
  end

  # This defines basic error checking for commands.  You can 
  # override this method entirely if you want more advanced processing. By default,
  # it will call any methods you define whose names start with 'check_'.
  #
  # Your custom error-checking methods should return 'nil' if everything's ok, otherwise 
  # return an error string (remember to translate!)
  # For example:
  #    def check_foo
  #     return t('your_plugin.some_error_message') if something_is_wrong
  #     return nil
  #   end
  
  def error_check
    # Two universal checks - require login and require args
    if (!client.logged_in? && !allow_without_login)
      return "You must be logged in to use this command."
    end
    
    if (required_args)
      required_args.each do |arg|
        
        if "#{arg}".strip.length == 0            
          return "Command is missing arguments."
        end
      end
    end
    
    self.methods.grep(/^check_/).sort.each do |m|
      error = send m
      if (error)
        return error
      end
    end
    return nil
  end
  
  # If you want to automatically check for required arguments, override this method and
  # return a hash with a list of arg variables and a help file to show if one is missing.
  # For example, this will prompt them to see 'help actors' if they forgot the actor name:
  #   def required_args
  #    {
  #      args: [ self.name ],
  #      help: 'actors'
  #    }
  #   end
  def required_args
    nil
  end
  
  # Most commands require you to be connected with a character.  For commands that work from
  # the connect screen, override this method and return true.
  def allow_without_login
    false
  end
  
  # Override this with the details of your command handling.
  def handle
    raise "#{self} didn't actually handle the command!"
  end    

  # Override this if you don't want logging at all, or don't want to log the full command - 
  # for instance to avoid logging a connect command for privacy of passwords.
  def log_command    
  end
  
  
  # ---------------------------------------------------------------------------------------------------
  # ---------------------------------------------------------------------------------------------------
  # COMMON UTILITIES
  #
  # These are some common things you'll use in many command handlers.
  # ---------------------------------------------------------------------------------------------------
  # ---------------------------------------------------------------------------------------------------
    
  # The enactor's room, or nil if not logged in.        
  def enactor_room
    @enactor ? @enactor.room : nil
  end
  
  # The enactor's name, or 'anonymous' if not logged in.    
  def enactor_name
    @enactor ? @enactor.name : "Anonymous"
  end
  
  # Strips leading and trailing spaces from an arg.  Returns nil if 'arg' is nil.
  def trim_arg(arg)  
    return nil if !arg
    return arg.strip
  end
  
  # Removes leading/trailing spaces from and arg and capitalizes its words (like a title)
  # Returns nil if 'arg' is nil.
  def titlecase_arg(arg)
    return nil if !arg
    return arg.strip.titlecase
  end
  
  # Converts an arg to all-uppercase and removes leading/trailing spaces.  Returns nil if 'arg' is nil
  def upcase_arg(arg)
    arg ? trim_arg(arg.upcase) : nil
  end
  
  # Converts an arg to all-lowercase and removes leading/trailing spaces.  Returns nil if 'arg' is nil
  def downcase_arg(arg)
    arg ? trim_arg(arg.downcase) : nil
  end
  
  # Converts an arg to an integer.  Returns nil if 'arg' is nil
  def integer_arg(arg)
    arg ? trim_arg(arg).to_i : nil
  end
  
  # Splits an argument into an array.  Returns nil if 'arg' is nil.  By default, splits at
  # spaces but you can pass something else (like to split at a comma)
  def list_arg(arg, split = " ")
    arg ? arg.split(split) : nil
  end
  
  # Splits an argument into an array and trims each item in the list.  Returns nil if 'arg' is nil.  
  # By default, splits at spaces but you can pass something else (like to split at a comma)
  def trimmed_list_arg(arg, split = " ")
    arg ? arg.split(split).map { |a| trim_arg(a) } : nil
  end

  # Splits an argument into an array and trims//help/s each item in the list.  Returns nil if 'arg' is nil.  
  # By default, splits at spaces but you can pass something else (like to split at a comma)
  def titlecase_list_arg(arg, split = " ")
    arg ? arg.split(split).map { |a| titlecase_arg(a) }.select { |a| !a.blank? } : nil
  end
end

class Command
  
  attr_accessor :raw, :prefix, :root, :page, :switch, :args
  
  def initialize(input)
    @raw = input ? input.chomp.lstrip : nil
    crack!         
  end    
  
  def crack!
    cracked = crack(@raw)
    @prefix = cracked[:prefix]
    @root = cracked[:root] ? cracked[:root].downcase : nil
    @page = cracked[:page]
    @switch = cracked[:switch] ? cracked[:switch].downcase : nil
    @args = cracked[:args]
  end
  
  def parse_args(args_regex)
    ArgParser.parse(args_regex, @args)
  end    
  
  def to_s
    "root: #{@root}\nswitch: #{@switch}\nargs: #{@args}"
  end
  
  def root_is?(root)
    @root == root
  end
  
  def root_only?
    !@switch && !@args
  end
  
  def switch_is?(switch)
    @switch == switch
  end

  def root_plus_switch
    @switch ? "#{@root}/#{@switch}" : @root
  end
  
  def crack(input)
    cracked = /^(?<prefix>[\/\+\=\@\&]?)(?<root>[^\d\s\/]+)(?<page>[\d]*)?(?<switch>\/[^\s\d]+)?(?<alt_page>[\d]+)?(?<args>.+)*/.match(input.strip)

    if (!cracked)      
      # Never allow root to be nil
      return { :prefix => nil, :root => input.chomp, :page => 1, :switch => nil, :args => nil }
    end

    prefix = cracked[:prefix].empty? ? nil : cracked[:prefix].strip
    root = cracked[:root].nil? ? input.chomp : cracked[:root].strip
    switch = cracked[:switch].nil? ? nil : cracked[:switch].rest("/")
    args = cracked[:args].nil? ? nil : cracked[:args].strip


    if (!cracked[:page] || cracked[:page].empty?)
      if (!cracked[:alt_page] || cracked[:alt_page].empty?)
        page = 1
      else
        page = cracked[:alt_page].strip.to_i
      end
    else
      page = cracked[:page].strip.to_i
    end

    {
      :prefix => prefix,
      :root => root,
      :page => page,
      :switch => switch,
      :args => args
    }
  end
end