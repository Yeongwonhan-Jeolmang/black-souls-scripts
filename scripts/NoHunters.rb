#==============================================================================
# ** No Hunters                               BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    The three hunters leave you alone, however many Sins you have:
#      Lindamea   the Black Knight, in many areas from 5 Sins
#      Miranda    in the Tainted Bog from 5 Sins
#      Hein       in Graveyard Town Elixir and the Black Court from 8 Sins
#
#  GOOD TO KNOW
#    - Lindamea and Miranda still appear, but stand still, and you can walk
#      right through them. To fight one, face her and press Enter, so you
#      can still recruit Miranda.
#    - "You sense a black presence" still shows: it tells you one is there.
#    - Hein stays as he is with fewer Sins: he talks to you, and only fights
#      if you choose to kill him.
#    - Baphomet isn't a hunter: from 5 Sins she still attacks when you talk
#      to her.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module NoHunters
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED  = true   # false = they hunt you as normal
  LINDAMEA = true   # false = the Black Knight still hunts you
  MIRANDA  = true   # false = Miranda still hunts you
  HEIN     = true   # false = Hein still attacks you

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  WAITING   = { 64 => :LINDAMEA, 78 => :MIRANDA }   # the switch their page waits for
  HEIN_MAPS = { 57 => 20, 133 => 16 }               # map => his event
  SINS      = 38

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  def self.on?(who)
    opt(:ENABLED) && opt(who)
  end

  # Whose hunting page is this, if it is one?
  def self.hunter(page)
    return nil unless page && page.trigger == 2 && page.condition.switch1_valid
    WAITING[page.condition.switch1_id]
  end

  def self.hein?(map, event, page)
    c = page.condition
    HEIN_MAPS[map] == event && page.trigger == 2 && c.variable_valid && c.variable_id == SINS && on?(:HEIN)
  end
end

class Game_Event
  #--------------------------------------------------------------------------
  # * Hein: leave out the page where he attacks
  #--------------------------------------------------------------------------
  alias nohunters_conditions_met? conditions_met?
  def conditions_met?(page)
    return false if NoHunters.hein?(@map_id, @event.id, page)
    nohunters_conditions_met?(page)
  end
  #--------------------------------------------------------------------------
  # * Lindamea and Miranda: stand still and start nothing
  #--------------------------------------------------------------------------
  alias nohunters_setup_page setup_page
  def setup_page(new_page)
    @nohunters_who = NoHunters.hunter(new_page)
    nohunters_setup_page(new_page)
  end

  def nohunters_calm?
    @nohunters_who && NoHunters.on?(@nohunters_who)
  end

  alias nohunters_update_self_movement update_self_movement
  def update_self_movement
    nohunters_update_self_movement unless nohunters_calm?
  end

  if method_defined?(:update_symbol_reaction)
    alias nohunters_update_symbol_reaction update_symbol_reaction
    def update_symbol_reaction
      nohunters_update_symbol_reaction unless nohunters_calm?
    end
  end

  alias nohunters_check_event_trigger_touch check_event_trigger_touch
  def check_event_trigger_touch(x, y)
    nohunters_check_event_trigger_touch(x, y) unless nohunters_calm?
  end
  #--------------------------------------------------------------------------
  # * Only Enter starts the fight, and they're never in the way
  #--------------------------------------------------------------------------
  alias nohunters_trigger_in? trigger_in?
  def trigger_in?(triggers)
    nohunters_calm? ? triggers.include?(0) : nohunters_trigger_in?(triggers)
  end

  alias nohunters_pos_nt? pos_nt?
  def pos_nt?(x, y)
    !nohunters_calm? && nohunters_pos_nt?(x, y)
  end
end

class Scene_Map
  #--------------------------------------------------------------------------
  # * Start: the menu may have just switched this, so look at the map again
  #--------------------------------------------------------------------------
  alias nohunters_start start
  def start
    nohunters_start
    $game_map.need_refresh = true
  end
end
