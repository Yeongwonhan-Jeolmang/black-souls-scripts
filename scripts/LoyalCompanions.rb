#==============================================================================
# ** Loyal Companions                         BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#      Jeanne     doesn't leave you when you have 10 Sins or more
#      Catherine  the same
#      Goose      stays with you after she's robbed you, also if you
#                 forgive her
#
#  GOOD TO KNOW
#    - Forgiving Goose goes straight to where you ask her to stay.
#    - The choices that lock Goose up still do.
#    - It can't bring back someone who already left. Switch it on first.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module LoyalCompanions
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED = true   # false = they can leave you, as normal

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  SINS    = 38
  LIMIT   = 10
  JEANNE  = [10, 30]    # Holy Forest: the page where she says goodbye
  BONFIRE = 1           # common event: Catherine leaves on a warp to the Holy Forest
  TENT    = [118, 4]    # Abandoned Tent: Goose, after the robbery
  FORGIVE = ["Forgive her", "Don't forgive"]
  STAY    = "I want you to be by my side"

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  def self.goodbye?(map, event, page)
    c = page.condition
    [map, event] == JEANNE && c.variable_valid && c.variable_id == SINS && opt(:ENABLED)
  end

  def self.catherine?(list, params)
    ce = $data_common_events[BONFIRE]
    ce && list.equal?(ce.list) && params == [1, SINS, 0, LIMIT, 1] && opt(:ENABLED)
  end

  def self.goose?(map, event, choices)
    [map, event] == TENT && choices == FORGIVE && opt(:ENABLED)
  end
end

class Game_Event
  #--------------------------------------------------------------------------
  # * Can this page show? Not the one where Jeanne leaves
  #--------------------------------------------------------------------------
  alias loyalcompanions_conditions_met? conditions_met?
  def conditions_met?(page)
    return false if LoyalCompanions.goodbye?(@map_id, @event.id, page)
    loyalcompanions_conditions_met?(page)
  end
end

class Game_Interpreter
  #--------------------------------------------------------------------------
  # * Conditional Branch: Catherine doesn't mind your Sins
  #--------------------------------------------------------------------------
  alias loyalcompanions_command_111 command_111
  def command_111
    return loyalcompanions_command_111 unless LoyalCompanions.catherine?(@list, @params)
    @branch[@indent] = false
    command_skip
  end
  #--------------------------------------------------------------------------
  # * Show Choices: remember that you forgave Goose
  #--------------------------------------------------------------------------
  alias loyalcompanions_setup_choices setup_choices
  def setup_choices(params)
    loyalcompanions_setup_choices(params)
    return unless LoyalCompanions.goose?(@map_id, @event_id, params[0])
    pick = $game_message.choice_proc
    $game_message.choice_proc = Proc.new do |n|
      pick.call(n)
      @loyalcompanions_stay = @branch[@indent] == 0
    end
  end
  #--------------------------------------------------------------------------
  # * When [**]: go on as if you'd asked her to stay
  #--------------------------------------------------------------------------
  alias loyalcompanions_command_402 command_402
  def command_402
    return loyalcompanions_command_402 unless @loyalcompanions_stay
    @loyalcompanions_stay = false
    at = @list.index { |c| c.code == 402 && c.parameters[1] == LoyalCompanions::STAY }
    return loyalcompanions_command_402 unless at
    deep = @list[at].indent
    deep.times { |i| @branch[i] = 1 }     # the choices around it: "Don't forgive"
    @branch[deep] = @list[at].parameters[0]
    @index = at
  end
end

class Scene_Map
  #--------------------------------------------------------------------------
  # * Start: the menu may have just switched this, so look at the map again
  #--------------------------------------------------------------------------
  alias loyalcompanions_start start
  def start
    loyalcompanions_start
    $game_map.need_refresh = true
  end
end
