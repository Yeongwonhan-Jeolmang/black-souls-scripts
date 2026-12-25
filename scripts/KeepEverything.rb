#==============================================================================
# ** Keep Everything                          BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Starting the next cycle no longer takes away your fairy tales, key
#    items and special rings.
#
#  GOOD TO KNOW
#    - Fairy tales on the shelves of Alice's Library come back to your bag,
#      since the shelves are emptied. You can put them up again.
#    - Kept key items: Desert Rose, Anti-Fairy, Invitation to Atlantica,
#      Jeanne's Ashes, Kraken's Tentacle and Alice's Ribbon.
#    - Two things are still taken, because they'd change the story: Leaf's
#      Ring turns the companion endings bad, and Breadcrumbs change Hansel
#      and Gretel's story.
#    - Companions, Sins, princesses, bosses and shelves reset as normal.
#    - Switch it on before you start the next cycle. It can't bring back
#      what an earlier one took.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module KeepEverything
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED     = true   # false = they're taken away as normal
  FAIRY_TALES = true   # keep the fairy tales
  KEY_ITEMS   = true   # keep the key items
  RINGS       = true   # keep the covenant rings and other special rings

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  NEXT_CYCLE = 201   # the common event that prepares the next cycle
  TALES      = (273..304).to_a
  KEYS       = [46, 51, 52, 55, 56, 179]
  RING_IDS   = [87, 88, 104, 105, 106, 107, 108, 113, 128, 137]

  # fairy tale => its shelf [map, event] in Alice's Library
  SHELVES = {
    273 => [101, 8],  274 => [101, 10], 275 => [101, 11], 276 => [101, 12], 277 => [101, 13], 278 => [101, 14],
    279 => [101, 15], 280 => [101, 16], 281 => [101, 17], 282 => [101, 18], 283 => [101, 19], 284 => [101, 20],
    285 => [101, 21], 286 => [101, 22], 287 => [101, 23], 288 => [101, 24], 289 => [101, 25], 296 => [101, 26],
    297 => [101, 29], 298 => [101, 31], 299 => [101, 32], 300 => [101, 30], 301 => [101, 28], 303 => [101, 27],
    291 => [104, 7],  290 => [104, 6],  292 => [104, 8],  293 => [104, 2],  294 => [104, 4],  295 => [104, 5],
    302 => [104, 9],  304 => [104, 10],
  }

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  # True while this command list is the one that prepares the next cycle.
  def self.next_cycle?(list)
    ce = $data_common_events[NEXT_CYCLE]
    ce && list.equal?(ce.list) && opt(:ENABLED)
  end

  def self.keep_item?(id)
    return opt(:FAIRY_TALES) if TALES.include?(id)
    KEYS.include?(id) && opt(:KEY_ITEMS)
  end

  # A tale on its shelf goes back in the bag before the shelves are emptied.
  def self.take_down(id)
    shelf = SHELVES[id]
    return unless shelf && $game_self_switches[[shelf[0], shelf[1], "A"]]
    $game_party.gain_item($data_items[id], 1) unless $game_party.has_item?($data_items[id])
  end
end

class Game_Interpreter
  #--------------------------------------------------------------------------
  # * Change Items: don't take what's kept
  #--------------------------------------------------------------------------
  alias keepeverything_command_126 command_126
  def command_126
    if @params[1] == 1 && KeepEverything.next_cycle?(@list) && KeepEverything.keep_item?(@params[0])
      KeepEverything.take_down(@params[0])
    else
      keepeverything_command_126
    end
  end
  #--------------------------------------------------------------------------
  # * Change Armor: the same for the rings
  #--------------------------------------------------------------------------
  alias keepeverything_command_128 command_128
  def command_128
    return if @params[1] == 1 && KeepEverything.next_cycle?(@list) &&
              KeepEverything::RING_IDS.include?(@params[0]) && KeepEverything.opt(:RINGS)
    keepeverything_command_128
  end
end
