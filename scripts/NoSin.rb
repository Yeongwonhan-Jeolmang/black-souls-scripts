#==============================================================================
# ** No Sin                                   BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Killing NPCs, cruel choices and everything else that normally adds a
#    Sin no longer does. Only the Sin is skipped: the NPC still dies, and
#    you still get the souls and items.
#
#  GOOD TO KNOW
#    - Sins you already have stay. Ezwald can still remove them.
#    - The Soul of Sinner item still gives you its Sin, because that's all
#      it does. Set SOUL_OF_SINNER to false to block that too.
#    - With fewer than 5 Sins the Black Knight and Miranda never appear.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module NoSin
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED        = true  # false = gain Sins as normal
  SOUL_OF_SINNER = true  # the Soul of Sinner item still adds a Sin

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  SIN_VARIABLE = 38   # how many Sins you have
  SINNER_EVENT = 34   # the common event the Soul of Sinner runs (罪人のソウル)

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  # True if this Control Variables command adds Sin and should be skipped.
  # Parameters: first variable, last variable, operation (1 = add), ...
  def self.skip?(params, list)
    return false unless params[0] == SIN_VARIABLE && params[1] == SIN_VARIABLE && params[2] == 1
    return false unless opt(:ENABLED)
    !(opt(:SOUL_OF_SINNER) && sinner_item?(list))
  end

  def self.sinner_item?(list)
    ce = $data_common_events[SINNER_EVENT]
    ce && list.equal?(ce.list)
  end
end

class Game_Interpreter
  #--------------------------------------------------------------------------
  # * Control Variables: don't add Sin (removing and resetting still work)
  #--------------------------------------------------------------------------
  alias nosin_command_122 command_122
  def command_122
    return if NoSin.skip?(@params, @list)
    nosin_command_122
  end
end
