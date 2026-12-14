# Adapted from AresMUSH code to work with Opal.

class String
  
  def first(sep)
    parts = self.partition(sep)  # Returns [head, sep, tail]
    return parts[0]
  end

  def rest(sep)
    parts = self.partition(sep)        # Returns [head, sep, tail]
    return "" if parts[1] == ""  # sep empty if not found
    return parts[2]
  end
  
  def before(sep)
    self.first(sep) # Just an alias
  end
  
  def after(sep)
    self.rest(sep)  # Just an alias
  end
  
  # Fairly crude - doesn't worry about helper words or anything.  Should suffice for MUSH purposes.
  def titlecase
    self.downcase.strip.gsub(/\b('?[a-z])/) { $1.capitalize }
  end
end



class Object
  def blank?
    self.to_s.empty?
  end
end
