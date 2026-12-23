#==============================================================================
# ** Pickup Fix                               BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Fixes a bug in the game itself: after summoning companions about twelve
#    times, the "Item GET!" messages stop showing (you still get the items).
#
#  WHY IT HAPPENS
#    Every summon makes a "Skill forgotten" message during the battle, where
#    it's never shown or removed. It keeps its line on the screen reserved,
#    so later messages appear higher and higher, until they're above the top.
#    This clears them when you're back on the map. Starting the game again
#    clears them too, but only until the next dozen summons.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script).
#
#==============================================================================

module PickupFix
  #============================================================================
  # SETTINGS
  #============================================================================

  ENABLED = true  # false = leave the game as it is

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================
end

class Spriteset_Map
  #--------------------------------------------------------------------------
  # * The game forgets the old messages here without removing them
  #--------------------------------------------------------------------------
  alias pickupfix_create_streffect create_streffect
  def create_streffect
    if PickupFix::ENABLED
      ($game_temp.streffect || []).each { |w| w.dispose if w && !w.disposed? }
      $game_temp.getinfo_size = []
    end
    pickupfix_create_streffect
  end
end
