#==============================================================================
# ** Keep Levelling                           BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Killing the Prayer Master no longer ends levelling up: once he's dead,
#    every bonfire also offers "Level Up".
#
#  GOOD TO KNOW
#    - It's the game's own level up, at the same price: you pick how many
#      souls to spend. You still hear his lines.
#    - Set ALWAYS to true to have it at bonfires while he's alive too.
#    - His shop isn't replaced.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module KeepLevelling
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED = true    # false = no more levels without him, as normal
  ALWAYS  = false   # true = bonfires offer it from the start

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  BONFIRE  = 1     # the bonfires' common event
  LEVEL_UP = 35    # the Prayer Master's "Level Up"
  DEAD     = 172   # switch: he's dead
  CHOICES  = ["Warp", "Leave"]

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  def self.offer?(list, choices)
    ce = $data_common_events[BONFIRE]
    ce && list.equal?(ce.list) && choices == CHOICES && opt(:ENABLED) && ($game_switches[DEAD] || opt(:ALWAYS))
  end
end

class Game_Interpreter
  #--------------------------------------------------------------------------
  # * Show Choices at a bonfire: one more
  #--------------------------------------------------------------------------
  alias keeplevelling_setup_choices setup_choices
  def setup_choices(params)
    return keeplevelling_setup_choices(params) unless KeepLevelling.offer?(@list, params[0])
    ChoiceNotes.read(self, params) if defined?(ChoiceNotes)
    ["Warp", "Level Up", "Leave"].each { |s| $game_message.choices.push(s) }
    $game_message.choice_cancel_type = 3
    $game_message.choice_proc = Proc.new do |n|
      @keeplevelling = (n == 1)
      @branch[@indent] = n == 0 ? 0 : 1   # afterwards "Level Up" goes on as "Leave" does
    end
  end

  alias keeplevelling_command_102 command_102
  def command_102
    keeplevelling_command_102
    return unless @keeplevelling
    @keeplevelling = false
    child = Game_Interpreter.new(@depth + 1)
    child.setup($data_common_events[KeepLevelling::LEVEL_UP].list, same_map? ? @event_id : 0)
    child.run
  end
end
