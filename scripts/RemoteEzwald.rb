#==============================================================================
# ** Remote Ezwald                            BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Press E on the map to have Ezwald remove your Sins from wherever you
#    are, for the 5,000 souls each that he always asks. One at a time, or
#    as many as you can pay for.
#
#  GOOD TO KNOW
#    - He has to know you first: talk to him once in the Holy Forest. He's
#      there after two major bosses.
#    - It doesn't work once he's dead. Set WITHOUT_HIM to true to have it
#      always.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module RemoteEzwald
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  OPEN_KEY    = 0x45    # E
  WITHOUT_HIM = false   # true = also before you've met him, and when he's dead

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  SINS  = 38                # variable
  PRICE = 5000
  MET   = [15, 10, "A"]     # self switch: you've talked to him
  DEAD  = 167               # switch

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  def self.sins; $game_variables[SINS]; end

  # Why he can't help, or nil.
  def self.problem
    unless opt(:WITHOUT_HIM)
      return "Ezwald is dead."                         if $game_switches[DEAD]
      return "Meet him in the Holy Forest first." unless $game_self_switches[MET]
    end
    return "You have no Sins."                         if sins <= 0
    return "You need #{number(PRICE)} souls for a Sin." if $game_party.gold < PRICE
    nil
  end

  # How many you can have removed now.
  def self.most
    problem ? 0 : [sins, $game_party.gold / PRICE].min
  end

  def self.remove(n)
    n = [n, most].min
    return false if n <= 0
    $game_party.lose_gold(PRICE * n)
    $game_variables[SINS] -= n
    true
  end

  def self.number(n); n.to_i.to_s.reverse.scan(/\d{1,3}/).join(",").reverse; end

  #--------------------------------------------------------------------------
  # * Hotkey (only while the game window is focused)
  #--------------------------------------------------------------------------
  GetAsyncKeyState    = Win32API.new('user32', 'GetAsyncKeyState', 'i', 'i')
  GetForegroundWindow = Win32API.new('user32', 'GetForegroundWindow', '', 'i')
  GAME_HWND = Win32API.new('user32', 'FindWindowA', 'pp', 'i').call('RGSS Player', 0)

  def self.poll_key
    down = (GetAsyncKeyState.call(OPEN_KEY) & 0x8000) != 0
    down &&= [0x10, 0x11, 0x12].all? { |k| (GetAsyncKeyState.call(k) & 0x8000) == 0 }   # not with Shift, Ctrl or Alt
    down &&= (GAME_HWND == 0 || GetForegroundWindow.call == GAME_HWND)
    @requested = true if down && !@was_down && SceneManager.scene.is_a?(Scene_Map)
    @was_down = down
  end

  def self.requested?;    @requested;         end
  def self.clear_request; @requested = false; end
end

#==============================================================================
# ** Windows
#==============================================================================
class Window_EzwaldInfo < Window_Base
  def initialize(x, y, width)
    super(x, y, width, fitting_height(4))
    refresh
  end

  def refresh
    contents.clear
    [["Sins", RemoteEzwald.sins], ["Souls", RemoteEzwald.number($game_party.gold)],
     ["Price for one Sin", RemoteEzwald.number(RemoteEzwald::PRICE)]].each_with_index do |(label, value), i|
      change_color(system_color)
      draw_text(4, i * line_height, 220, line_height, label)
      change_color(normal_color)
      draw_text(4, i * line_height, contents.width - 8, line_height, value.to_s, 2)
    end
    change_color(knockout_color)
    draw_text(4, 3 * line_height, contents.width - 8, line_height, RemoteEzwald.problem.to_s)
    change_color(normal_color)
  end
end

class Window_EzwaldCommand < Window_Command
  def window_width; 400; end

  def make_command_list
    n = RemoteEzwald.most
    add_command("Remove 1 Sin", :one, n >= 1)
    label = n > 1 ? "Remove #{n} Sins for #{RemoteEzwald.number(n * RemoteEzwald::PRICE)} souls" : "Remove more"
    add_command(label, :all, n > 1)
    add_command("Close", :cancel)
  end
end

class Scene_RemoteEzwald < Scene_MenuBase
  def start
    super
    @command_window = Window_EzwaldCommand.new(120, 0)
    @info_window    = Window_EzwaldInfo.new(120, 0, 400)
    top = (Graphics.height - @info_window.height - @command_window.height) / 2
    @info_window.y    = top
    @command_window.y = top + @info_window.height
    @command_window.set_handler(:one,    lambda { remove(1) })
    @command_window.set_handler(:all,    lambda { remove(RemoteEzwald.most) })
    @command_window.set_handler(:cancel, method(:return_scene))
  end

  def remove(n)
    Sound.play_shop if RemoteEzwald.remove(n)
    @info_window.refresh
    @command_window.refresh
    @command_window.select(2) if RemoteEzwald.most == 0
    @command_window.activate
  end

  def update
    super
    RemoteEzwald.clear_request
  end
end

#==============================================================================
# ** Hotkey
#==============================================================================
class << Input
  alias remoteezwald_update update
  def update
    remoteezwald_update
    RemoteEzwald.poll_key rescue nil
  end
end

class Scene_Map < Scene_Base
  alias remoteezwald_update update
  def update
    remoteezwald_update
    remoteezwald_check_open
  end

  def remoteezwald_check_open
    return unless RemoteEzwald.requested?
    if scene_changing? || $game_map.interpreter.running? || $game_message.visible
      RemoteEzwald.clear_request
      return
    end
    return if $game_player.moving?
    RemoteEzwald.clear_request
    Sound.play_ok
    SceneManager.call(Scene_RemoteEzwald)
  end
end
