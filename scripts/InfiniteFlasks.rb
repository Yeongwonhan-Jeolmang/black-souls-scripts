#==============================================================================
# ** Infinite Flasks                          BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Herb Flasks and Herb Flasks M never run out: drinking one doesn't use
#    it up, in or out of battle, and missing ones are filled back up.
#
#    With REFILL_ONLY on it's gentler: flasks are used up as normal, and
#    you get them all back after every battle.
#
#  GOOD TO KNOW
#    - You're filled up to the number of flasks a bonfire would give you,
#      so finding more flasks in the game still matters.
#    - Other items are used up as normal.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module InfiniteFlasks
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED     = true   # false = flasks work as normal
  REFILL_ONLY = false  # true = used up as normal, refilled after each battle

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # Flask item => the variable with how many a bonfire gives you.
  #   1 Herb Flask   2 Herb Flask M
  FLASKS = { 1 => 1, 2 => 2 }

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  def self.endless?
    opt(:ENABLED) && !opt(:REFILL_ONLY)
  end

  def self.flask?(item)
    item.is_a?(RPG::Item) && FLASKS.key?(item.id)
  end

  # Fill up to the bonfire amount. Never takes flasks away.
  def self.refill
    FLASKS.each do |id, var|
      missing = $game_variables[var] - $game_party.item_number($data_items[id])
      $game_party.gain_item($data_items[id], missing) if missing > 0
    end
  end
end

class Game_Party < Game_Unit
  #--------------------------------------------------------------------------
  # * Drinking a flask doesn't use it up
  #--------------------------------------------------------------------------
  alias infiniteflasks_consume_item consume_item
  def consume_item(item)
    return if InfiniteFlasks.flask?(item) && InfiniteFlasks.endless?
    infiniteflasks_consume_item(item)
  end
end

class << BattleManager
  #--------------------------------------------------------------------------
  # * Refill after every battle (won or escaped)
  #--------------------------------------------------------------------------
  alias infiniteflasks_battle_end battle_end
  def battle_end(result)
    infiniteflasks_battle_end(result)
    InfiniteFlasks.refill if InfiniteFlasks.opt(:ENABLED)
  end
end

class Scene_Map < Scene_Base
  #--------------------------------------------------------------------------
  # * Coming back to the map: fill up what was used before switching it on
  #--------------------------------------------------------------------------
  alias infiniteflasks_start start
  def start
    infiniteflasks_start
    InfiniteFlasks.refill if InfiniteFlasks.endless?
  end
end
