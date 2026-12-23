#==============================================================================
# ** Infinite Items                           BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Using an item from the menu or in battle no longer uses it up: herbs,
#    flasks, bombs, resins, Homeward Bonedust and so on.
#
#  GOOD TO KNOW
#    - Items that give you something for good are still used up: souls,
#      permanent stat boosts, and sorcery and miracle scrolls. Otherwise
#      one of them would be worth endless levels. Set ONE_TIME_ITEMS to
#      true if you want those to last forever too.
#    - Items that events take from you (keys, quest hand-ins, gifts),
#      materials and selling work as normal.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module InfiniteItems
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED        = true   # false = items are used up as normal
  ONE_TIME_ITEMS = false  # true = souls, stat boosts and scrolls last forever too
  EXCLUDE_IDS    = []     # item numbers that still get used up as normal

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  def self.keep?(item)
    return false unless opt(:ENABLED) && item.is_a?(RPG::Item) && !EXCLUDE_IDS.include?(item.id)
    opt(:ONE_TIME_ITEMS) || !one_time?(item)
  end

  # Raises a stat (effect 42), teaches a skill (43), or runs an event (44)
  # that gives souls.
  def self.one_time?(item)
    item.effects.any? do |e|
      e.code == 42 || e.code == 43 || (e.code == 44 && gives_souls?(e.data_id))
    end
  end

  def self.gives_souls?(event_id)
    event = $data_common_events[event_id]
    event && event.list.any? { |c| c.code == 125 && c.parameters[0] == 0 }
  end
end

class Game_Party < Game_Unit
  #--------------------------------------------------------------------------
  # * Using an item
  #--------------------------------------------------------------------------
  alias infiniteitems_consume_item consume_item
  def consume_item(item)
    return if InfiniteItems.keep?(item)
    infiniteitems_consume_item(item)
  end
end
