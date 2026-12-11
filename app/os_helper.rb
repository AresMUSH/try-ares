# Credit: TryRuby
class OSHelper
  def self.navigator
    $window&.navigator
  end

  def self.ios?
    navigator&.user_agent&.match?(/\b(iPad|iPhone|iPod)\b/) || false
  end

  def self.macos?
    navigator&.user_agent&.match?(/\bMac\b/) || false
  end
end