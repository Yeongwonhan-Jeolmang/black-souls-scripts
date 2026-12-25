#==============================================================================
# ** Kill Confirm                             BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Picking "Kill" in a conversation asks "Are you sure?" first. The cursor
#    starts on "No", and Esc also means no.
#
#  GOOD TO KNOW
#    - It covers every choice that starts with "Kill", such as "Kill both".
#    - The Prayer Master already asks this himself, so you aren't asked
#      twice there.
#    - Choices that lose someone without the word "Kill" aren't covered.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module KillConfirm
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED = true   # false = no question

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # The Prayer Master in the Holy Forest, who has his own "Are you sure?"
  HIS_MAP     = 10
  HIS_CHOICES = [["Level Up", "Buy Equipment", "Kill", "Leave"], ["Kill", "Nevermind"]]

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  def self.ask?(choices, index)
    return false unless index >= 0 && choices[index].to_s =~ /\AKill\b/ && opt(:ENABLED)
    !($game_map.map_id == HIS_MAP && HIS_CHOICES.include?(choices))
  end
end

#==============================================================================
# ** Window_ChoiceList - asks in the same window, then puts the choices back
#==============================================================================
class Window_ChoiceList
  #--------------------------------------------------------------------------
  # * Enter
  #--------------------------------------------------------------------------
  alias killconfirm_process_ok process_ok
  def process_ok
    if @killconfirm
      yes = (index == 1)
      killconfirm_back
      return killconfirm_process_ok if yes
      Sound.play_cancel
      Input.update
    elsif KillConfirm.ask?($game_message.choices, index)
      Sound.play_ok
      Input.update
      killconfirm_ask
    else
      killconfirm_process_ok
    end
  end
  #--------------------------------------------------------------------------
  # * Esc: back to the choices
  #--------------------------------------------------------------------------
  alias killconfirm_process_cancel process_cancel
  def process_cancel
    return killconfirm_process_cancel unless @killconfirm
    killconfirm_back
    Sound.play_cancel
    Input.update
  end

  alias killconfirm_cancel_enabled? cancel_enabled?
  def cancel_enabled?
    @killconfirm ? true : killconfirm_cancel_enabled?
  end

  def killconfirm_ask
    @killconfirm = [$game_message.choices.dup, index]
    $game_message.choices.replace(["No", "Yes, kill"])
    killconfirm_show(0)
    @killconfirm_title = Window_KillConfirm.new(self, @message_window)
  end

  def killconfirm_back
    choices, picked = @killconfirm
    @killconfirm = nil
    killconfirm_close_title
    $game_message.choices.replace(choices)
    killconfirm_show(picked)
  end

  def killconfirm_show(row)
    update_placement
    refresh
    select(row)
  end

  def killconfirm_close_title
    @killconfirm_title.dispose if @killconfirm_title && !@killconfirm_title.disposed?
    @killconfirm_title = nil
  end

  alias killconfirm_dispose dispose
  def dispose
    killconfirm_close_title
    killconfirm_dispose
  end
end

class Window_KillConfirm < Window_Base
  TEXT = "Are you sure?"

  def initialize(list, message)
    super(0, 0, 200, fitting_height(1))
    self.width = text_size(TEXT).width + 16 + standard_padding * 2
    create_contents
    self.x = Graphics.width - width
    self.y = list.y < message.y ? list.y - height : list.y + list.height
    self.z = list.z + 1
    draw_text(0, 0, contents.width, line_height, TEXT, 1)
  end
end
