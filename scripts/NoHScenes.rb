#==============================================================================
# ** No H-Scenes                              BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    - Skips every H-scene. The game has its own setting for this (the
#      "carnal acts" question when you make a character), but no way to
#      change it afterwards in a normal playthrough. This turns it on for
#      any save.
#    - Removes the choices that lead to one, such as forcing yourself on
#      somebody. The other choices stay as they were.
#    - The "Rape" choice has a setting of its own: gone completely, or
#      still there but greyed out, so it can't be picked. Or off:
#      then it's left as the game has it. The scene is still skipped.
#    - Skips the bathing events by the Holy Forest.
#
#  GOOD TO KNOW
#    - Nothing you need is lost. Scenes that belong to the story, like a
#      princess's covenant or giving a companion souls, still count: only
#      the scene itself is left out.
#    - Red Hood still has to be paid once before she'll join you. That
#      choice now reads "Give her 3,000 souls".
#    - Companions can't be taken to a room in the Hotel Poseidon. If your
#      save is already in one, the choice there reads "Leave the room".
#    - It doesn't change enemy art, or remarks in normal conversations.
#    - It doesn't touch your save. Switch it off and the game goes back to
#      what you answered when you made your character.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module NoHScenes
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED      = true  # false = the game's own setting decides
  HIDE_CHOICES = true  # also remove the choices that lead to a scene
  RAPE_CHOICE  = :hide # :hide = that choice is gone, :grey = it's greyed out and
                       # can't be picked. Either way, also without HIDE_CHOICES.
                       # :off = left as the game has it, also with HIDE_CHOICES
  SKIP_BATHS   = true  # also skip the bathing events

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  SKIP_SWITCH = 20    # the game's own "don't show H-scenes"
  SCENES      = (74..142).to_a + (213..221).to_a   # common events
  BATHS       = (222..230).to_a

  # On while a bathing event has been seen; the game shows each one once.
  BATH_SWITCHES = [510, 512, 514, 517, 519, 521, 523, 525, 527]

  RAPE   = "Rape"
  HIDDEN = ["Undress her", "Reward me with your body", "Make love", "Make love with the two",
            "Become my sex slave", "Make her into a sex slave", "Buy her body"]

  # Needed to get on with the game, so they're reworded instead. What's said
  # after picking one of the first two is left out as well.
  REWORDED = { "I want to buy your body" => "Give her 3,000 souls",
               "I want to buy Red Hood"  => "Ask her to join you" }
  QUIET    = ["I want to buy your body", "Make love"]

  HOTEL      = 84     # the hotel's desk: "Stay" books a room
  HOTEL_ROOM = 120    # you can't leave it without choosing "Make love"

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  # Switches that read as on while the mod is, without being changed.
  def self.on?(switch)
    return opt(:ENABLED) if switch == SKIP_SWITCH
    BATH_SWITCHES.include?(switch) && opt(:ENABLED) && opt(:SKIP_BATHS)
  end

  # Common events that shouldn't run at all, wherever they're started from.
  def self.skip?(event)
    return false unless opt(:ENABLED)
    SCENES.include?(event) || (BATHS.include?(event) && opt(:SKIP_BATHS))
  end

  # Still in the list, but it can't be picked.
  def self.greyed?(text)
    text == RAPE && opt(:ENABLED) && opt(:RAPE_CHOICE) == :grey
  end

  # The choices to show, as [original number, text], or nil to leave the
  # list alone.
  def self.choices(list)
    return nil unless opt(:ENABLED)
    others = opt(:HIDE_CHOICES)
    map  = $game_map.map_id
    kept = []
    list.each_with_index do |text, i|
      if text == RAPE
        kept << [i, text] unless opt(:RAPE_CHOICE) == :hide
      elsif !others
        kept << [i, text]
      elsif map == HOTEL_ROOM && text == "Make love"
        kept << [i, "Leave the room"]
      elsif !HIDDEN.include?(text) && !(map == HOTEL && text == "Stay")
        kept << [i, REWORDED[text] || text]
      end
    end
    kept.empty? || kept.map { |_, t| t } == list ? nil : kept
  end
end

class Game_Switches
  #--------------------------------------------------------------------------
  # * Get Switch: only what's read changes, never what's stored
  #--------------------------------------------------------------------------
  alias nohscenes_get []
  def [](switch_id)
    NoHScenes.on?(switch_id) || nohscenes_get(switch_id)
  end
end

class Game_Interpreter
  #--------------------------------------------------------------------------
  # * Call Common Event
  #--------------------------------------------------------------------------
  alias nohscenes_command_117 command_117
  def command_117
    return if NoHScenes.skip?(@params[0])
    nohscenes_command_117
  end

  #--------------------------------------------------------------------------
  # * Show Choices, without the hidden ones. Each choice left still leads to
  #   its own branch, and Esc to the one it always did.
  #--------------------------------------------------------------------------
  alias nohscenes_setup_choices setup_choices
  def setup_choices(params)
    kept = NoHScenes.choices(params[0])
    return nohscenes_setup_choices(params) unless kept
    cancel = params[1]
    if cancel.between?(1, params[0].size)
      place  = kept.index { |i, _| i == cancel - 1 }
      cancel = place ? place + 1 : 0
    end
    ChoiceNotes.read(self, params) if defined?(ChoiceNotes)
    kept.each { |_, text| $game_message.choices.push(text) }
    $game_message.choice_cancel_type = cancel
    $game_message.choice_proc = Proc.new do |n|
      picked = kept[n] ? kept[n][0] : n   # n is 4 for "when cancelled"
      @branch[@indent] = picked
      @nohscenes_quiet = @indent if kept[n] && kept[n][1] != params[0][picked] && NoHScenes::QUIET.include?(params[0][picked])
    end
  end

  #--------------------------------------------------------------------------
  # * Show Text: left out inside a reworded choice
  #--------------------------------------------------------------------------
  alias nohscenes_command_101 command_101
  def command_101
    @nohscenes_quiet = nil if @nohscenes_quiet && @indent <= @nohscenes_quiet
    return nohscenes_command_101 unless @nohscenes_quiet
    @index += 1 while next_event_code == 401
  end

  alias nohscenes_clear clear
  def clear
    nohscenes_clear
    @nohscenes_quiet = nil
  end
end

class Window_ChoiceList < Window_Command
  #--------------------------------------------------------------------------
  # * A greyed out choice: Enter only buzzes on it
  #--------------------------------------------------------------------------
  alias nohscenes_make_command_list make_command_list
  def make_command_list
    nohscenes_make_command_list
    @list.each { |c| c[:enabled] = false if NoHScenes.greyed?(c[:name]) }
  end

  alias nohscenes_draw_item draw_item
  def draw_item(index)
    return nohscenes_draw_item(index) if command_enabled?(index)
    reset_font_settings
    change_color(normal_color, false)
    draw_text(item_rect_for_text(index), command_name(index))
    change_color(normal_color)
  end
end
