#==============================================================================
# ** No Deadlines                             BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Four companions can no longer be lost by getting too far in the story:
#      Elma       stays in her Match Shop after the 4th princess
#      Jeanne     Keto stays in the Skeleton Maze to revive her
#      Catherine  stays herself in the Cathedral
#      Goose      stays in her cage after the 4th major boss
#
#  GOOD TO KNOW
#    - It also works afterwards: if one of them has already turned into a
#      beast and you haven't killed it, she's back to normal.
#    - Someone who was killed stays dead, and choices can still lose them:
#      what you tell Goose, going over 10 Sins with Jeanne or Catherine, or
#      going into Elma's fight while the Pied Piper is alive.
#    - The beasts they'd turn into don't appear while this is on. Ending C
#      needs the fairy tales some of them drop, so switch it off for those.
#    - Victoria's deadline (the Knight in Armor) isn't changed.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module NoDeadlines
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED = true   # false = the deadlines count as normal

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # Event pages that only show once it's too late:
  #   [map, events, what the page waits for, its number]
  LATE = [
    [27,  [73] + (74..90).to_a, :var, 34],    # Elma as a beast, and the fire around her
    [37,  [55] + (58..62).to_a, :var, 11],    # Goose as a beast
    [119, [7],                  :var, 34],    # Keto gone
    [68,  [66],                 :sw,  204],   # Catherine as a beast
  ]
  CATHERINE = 204   # switched on at the Cathedral's door once it's too late

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  def self.late?(map, event, page)
    row = LATE.find { |m, ids, _, _| m == map && ids.include?(event) }
    return false unless row && opt(:ENABLED)
    c = page.condition
    return c.variable_valid && c.variable_id == row[3] if row[2] == :var
    c.switch1_valid && c.switch1_id == row[3]
  end
end

class Game_Event
  #--------------------------------------------------------------------------
  # * Can this page show? Not the ones that say it's too late
  #--------------------------------------------------------------------------
  alias nodeadlines_conditions_met? conditions_met?
  def conditions_met?(page)
    return false if NoDeadlines.late?(@map_id, @event.id, page)
    nodeadlines_conditions_met?(page)
  end
end

class Game_Interpreter
  #--------------------------------------------------------------------------
  # * Control Switches: Catherine never turns
  #--------------------------------------------------------------------------
  alias nodeadlines_command_121 command_121
  def command_121
    return if @params == [NoDeadlines::CATHERINE, NoDeadlines::CATHERINE, 0] && NoDeadlines.opt(:ENABLED)
    nodeadlines_command_121
  end
end

class Scene_Map
  #--------------------------------------------------------------------------
  # * Start: the menu may have just switched this, so look at the map again
  #--------------------------------------------------------------------------
  alias nodeadlines_start start
  def start
    nodeadlines_start
    $game_map.need_refresh = true
  end
end
