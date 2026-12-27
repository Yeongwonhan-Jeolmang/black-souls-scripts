#==============================================================================
# ** No Deadlines                             BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Five companions can no longer be lost by getting too far in the story:
#      Elma       stays in her Match Shop after the 4th princess
#      Jeanne     Keto stays in the Skeleton Maze to revive her
#      Catherine  stays herself in the Cathedral
#      Goose      stays in her cage after the 4th major boss
#      Victoria   stays in the House of Truth when you go to Fort Ivern or
#                 beat the Knight in Armor
#
#  GOOD TO KNOW
#    - It also works afterwards: if one of them has already turned into a
#      beast and you haven't killed it, she's back to normal. Victoria is
#      back too if you found her dead there.
#    - Someone who was killed stays dead, and choices can still lose them:
#      what you tell Goose, going over 10 Sins with Jeanne or Catherine, or
#      going into Elma's fight while the Pied Piper is alive.
#    - The beasts they'd turn into don't appear while this is on. Ending C
#      needs the fairy tales some of them drop, so switch it off for those.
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
    [111, [2, 4],               :sw,  98],    # Victoria gone, and her body
    [111, [2, 4],               :sw,  46],    # the same after the Knight in Armor
  ]
  CATHERINE = 204   # switched on at the Cathedral's door once it's too late
  VICTORIA  = { :dead => [98, 162], :joined => 122 }
  # The Knight in Armor, and the way to Fort Ivern: [map, events]
  VICTORIA_LOST_AT = [[34, [32]], [27, [58, 59, 60]]]

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  def self.late?(map, event, page)
    rows = LATE.select { |m, ids, _, _| m == map && ids.include?(event) }
    return false if rows.empty? || !opt(:ENABLED)
    c = page.condition
    rows.any? do |_, _, kind, id|
      kind == :var ? c.variable_valid && c.variable_id == id : c.switch1_valid && c.switch1_id == id
    end
  end

  # Is this the step that turns Catherine, or loses Victoria?
  def self.loses?(map, event, params)
    return false unless params[0] == params[1] && params[2] == 0 && opt(:ENABLED)
    return true if params[0] == CATHERINE
    VICTORIA[:dead].include?(params[0]) && VICTORIA_LOST_AT.any? { |m, ids| m == map && ids.include?(event) }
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
  # * Control Switches: Catherine never turns, Victoria doesn't die
  #--------------------------------------------------------------------------
  alias nodeadlines_command_121 command_121
  def command_121
    return if NoDeadlines.loses?(@map_id, @event_id, @params)
    nodeadlines_command_121
    v = NoDeadlines::VICTORIA
    return unless @params == [v[:joined], v[:joined], 0] && NoDeadlines.opt(:ENABLED)
    v[:dead].each { |id| $game_switches[id] = false }   # recruited after all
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
