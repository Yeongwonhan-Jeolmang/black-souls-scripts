#==============================================================================
# ** Free Upgrades                            BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Rops reinforces weapons without using any ore, and you don't need to
#    have any. (He never charges souls, only ore.)
#
#  GOOD TO KNOW
#    - He still says how much ore he needs. Just answer "Yes".
#    - Each visit still goes up one level at a time, to +10.
#    - It also works at his forge if he's gone.
#    - Ore you own isn't touched, and can still be sold.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module FreeUpgrades
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED = true  # false = reinforcing uses ore as normal

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  FORGE_EVENT   = 5                  # the common event for reinforcing (武器強化)
  ORE_VARIABLES = [15, 16, 17, 18]   # where it notes how much ore you have
  ORE_ITEMS     = [26, 27, 28, 29]   # Shard, Large Shard, Chunk, Slab
  ENOUGH        = 99

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  # True while this command list is the game's reinforcing event.
  def self.forging?(list)
    ce = $data_common_events[FORGE_EVENT]
    ce && list.equal?(ce.list) && opt(:ENABLED)
  end
end

class Game_Interpreter
  #--------------------------------------------------------------------------
  # * Control Variables: the forge counts your ore as plenty
  #--------------------------------------------------------------------------
  alias freeupgrades_command_122 command_122
  def command_122
    freeupgrades_command_122
    if FreeUpgrades::ORE_VARIABLES.include?(@params[0]) && FreeUpgrades.forging?(@list)
      $game_variables[@params[0]] = FreeUpgrades::ENOUGH
    end
  end
  #--------------------------------------------------------------------------
  # * Change Items: the forge doesn't take ore
  #--------------------------------------------------------------------------
  alias freeupgrades_command_126 command_126
  def command_126
    return if FreeUpgrades::ORE_ITEMS.include?(@params[0]) && @params[1] == 1 && FreeUpgrades.forging?(@list)
    freeupgrades_command_126
  end
end
