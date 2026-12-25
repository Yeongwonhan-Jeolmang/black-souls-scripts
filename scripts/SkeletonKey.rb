#==============================================================================
# ** Skeleton Key                             BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Doors that need a Master Key open without one, and Master Keys are
#    never used up.
#
#  GOOD TO KNOW
#    - Freeing Goose works without a key too.
#    - Doors that open through the story, or with something else, stay as
#      they are.
#    - The Route Finder counts these doors as open.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module SkeletonKey
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED = true   # false = doors need Master Keys and use them up

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  KEY = 47   # Master Key

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  def self.on?
    opt(:ENABLED)
  end
end

class Game_Event
  #--------------------------------------------------------------------------
  # * Can this page show? Leave out the question whether you have a key
  #--------------------------------------------------------------------------
  alias skeletonkey_conditions_met? conditions_met?
  def conditions_met?(page)
    c = page.condition
    return skeletonkey_conditions_met?(page) unless c.item_valid && c.item_id == SkeletonKey::KEY && SkeletonKey.on?
    copy = page.dup      # the game's own data stays as it is
    copy.condition = c.dup
    copy.condition.item_valid = false
    skeletonkey_conditions_met?(copy)
  end
end

class Game_Interpreter
  #--------------------------------------------------------------------------
  # * Change Items: don't use up a key
  #--------------------------------------------------------------------------
  alias skeletonkey_command_126 command_126
  def command_126
    return if @params[0] == SkeletonKey::KEY && @params[1] == 1 && SkeletonKey.on?
    skeletonkey_command_126
  end
end

class Scene_Map
  #--------------------------------------------------------------------------
  # * Start: the menu may have just switched this, so look at the map again
  #--------------------------------------------------------------------------
  alias skeletonkey_start start
  def start
    skeletonkey_start
    $game_map.need_refresh = true
  end
end
