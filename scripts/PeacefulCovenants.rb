#==============================================================================
# ** Peaceful Covenants                       BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Snow White accepts your covenant while Rapunzel, the Little Mermaid
#    and Princess Frog are still alive.
#
#  GOOD TO KNOW
#    - Choose "Enter covenant", talk to her again and choose "I've killed
#      them". She believes you. What she says doesn't change, so she still
#      talks as if they were dead.
#    - The other three stay alive. Their own covenants, fights and prices
#      are as always.
#    - It counts as one princess dealt with, as it normally does.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module PeacefulCovenants
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED = true   # false = she checks, as normal

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # Snow White's event, and the switches that say the others are dead.
  MAP, EVENT = 53, 5
  DEAD       = [177, 178, 179]   # Little Mermaid, Rapunzel, Princess Frog

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end
end

class Game_Interpreter
  #--------------------------------------------------------------------------
  # * Conditional Branch: only the three questions she asks, only in her event
  #--------------------------------------------------------------------------
  alias peacefulcovenants_command_111 command_111
  def command_111
    pc = PeacefulCovenants
    if @map_id == pc::MAP && @event_id == pc::EVENT && @params[0] == 0 &&
       pc::DEAD.include?(@params[1]) && @params[2] == 0 && pc.opt(:ENABLED)
      @branch[@indent] = true
    else
      peacefulcovenants_command_111
    end
  end
end
