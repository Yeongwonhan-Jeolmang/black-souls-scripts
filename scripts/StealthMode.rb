#==============================================================================
# ** Stealth Mode                             BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    - Enemies on the map never notice you, run at you or follow you, not
#      even right next to them. One already chasing you gives up. The Black
#      Knight and Miranda stop hunting you too.
#    - Enemies can't start a fight by moving into you or your companions.
#    - You can still walk into an enemy on purpose: that starts the fight
#      as normal, and from behind you get the first strike.
#    - You look see-through while it's on, like with Unseen Powder.
#
#  GOOD TO KNOW
#    - Bosses, story fights and scripted ambushes aren't affected.
#    - It has no step limit, and the places that end Unseen Powder early
#      don't end it.
#    - It isn't Unseen Powder: sneaking past the One Who Observes at the
#      Observed River still takes the real item. Using the item while this
#      is on works as usual.
#
#  CONTROLS
#    Press F4 anywhere to switch it on or off. A banner shows STEALTH MODE
#    ENABLED / DISABLED. The setting is remembered between sessions (in
#    ModToggles.dat).
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module StealthMode
  #============================================================================
  # SETTINGS  (the Mod Menu can also change most of these in-game)
  #============================================================================

  TOGGLE_KEY     = 0x73   # on/off key (Windows key code); 0x73 = F4
  START_ENABLED  = false  # on or off the very first time; later your choice is kept
  SHOW_BANNER    = true   # show the on/off banner
  NO_ENEMY_BUMPS = true   # map enemies can't start fights by moving into you
  SEE_THROUGH    = true   # look see-through while it's on

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  #--------------------------------------------------------------------------
  # * On/off state (saved in ModToggles.dat)
  #--------------------------------------------------------------------------
  SAVE_FILE = "ModToggles.dat"
  SAVE_KEY  = :stealth_mode

  def self.enabled?
    @enabled = load_setting if @enabled.nil?
    @enabled
  end

  def self.load_setting
    data = File.exist?(SAVE_FILE) ? load_data(SAVE_FILE) : {}
    data.key?(SAVE_KEY) ? data[SAVE_KEY] : START_ENABLED
  rescue
    START_ENABLED
  end

  def self.save_setting
    data = (File.exist?(SAVE_FILE) ? load_data(SAVE_FILE) : {}) rescue {}
    data = {} unless data.is_a?(Hash)
    data[SAVE_KEY] = @enabled
    save_data(data, SAVE_FILE)
  rescue
  end

  def self.set(on)
    @enabled = !!on
    save_setting
    if StealthMode.opt(:SHOW_BANNER)
      StealthBanner.show(@enabled ? "STEALTH MODE ENABLED" : "STEALTH MODE DISABLED",
                         @enabled ? Color.new(120, 200, 255) : Color.new(192, 192, 192))
    end
    Sound.play_ok rescue nil
  end

  def self.toggle
    set(!enabled?)
  end

  #--------------------------------------------------------------------------
  # * Hotkey (only while the game window is focused)
  #--------------------------------------------------------------------------
  GetAsyncKeyState    = Win32API.new('user32', 'GetAsyncKeyState', 'i', 'i')
  GetForegroundWindow = Win32API.new('user32', 'GetForegroundWindow', '', 'i')
  GAME_HWND = Win32API.new('user32', 'FindWindowA', 'pp', 'i').call('RGSS Player', 0)

  def self.poll_key
    down = (GetAsyncKeyState.call(TOGGLE_KEY) & 0x8000) != 0
    down &&= (GetAsyncKeyState.call(0x10) & 0x8000) == 0   # Shift+key belongs to another mod
    down &&= (GetAsyncKeyState.call(0x12) & 0x8000) == 0   # Alt+F4 closes the game
    down &&= (GAME_HWND == 0 || GetForegroundWindow.call == GAME_HWND)
    toggle if down && !@was_down
    @was_down = down
  end
end

#==============================================================================
# ** Game_Event - enemies don't notice, chase or bump into you
#==============================================================================
class Game_Event < Game_Character
  # An enemy that hunts you with the editor's own "Approach" movement
  # instead of the encounter script (Black Knight, Miranda).
  def stealthmode_hunter?
    @move_type == 2 && @trigger == 2
  end

  # An event that starts a battle when it touches you.
  def stealthmode_enemy?
    @symbol_encount || stealthmode_hunter? ||
      (@trigger == 2 && @list && @list.any? { |c| c.code == 301 })
  end
  #--------------------------------------------------------------------------
  # * The encounter script asks this before noticing or chasing you
  #--------------------------------------------------------------------------
  alias stealthmode_active_symbol_encount? active_symbol_encount?
  def active_symbol_encount?
    if StealthMode.enabled?
      @forming = false
      return false
    end
    stealthmode_active_symbol_encount?
  end
  #--------------------------------------------------------------------------
  # * Hunters stand still (movement set by events still works)
  #--------------------------------------------------------------------------
  alias stealthmode_update_self_movement update_self_movement
  def update_self_movement
    return if StealthMode.enabled? && stealthmode_hunter?
    stealthmode_update_self_movement
  end
  #--------------------------------------------------------------------------
  # * An enemy moving into you doesn't start the fight
  #--------------------------------------------------------------------------
  alias stealthmode_check_event_trigger_touch check_event_trigger_touch
  def check_event_trigger_touch(x, y)
    return if StealthMode.enabled? && StealthMode.opt(:NO_ENEMY_BUMPS) && stealthmode_enemy?
    stealthmode_check_event_trigger_touch(x, y)
  end
end

#==============================================================================
# ** Game_Player - look see-through (not during events, as with the item)
#==============================================================================
class Game_Player < Game_Character
  alias stealthmode_update_symbol_opacity update_symbol_opacity
  def update_symbol_opacity
    stealthmode_update_symbol_opacity
    return unless StealthMode.enabled? && StealthMode.opt(:SEE_THROUGH)
    @opacity = [@opacity, 128].min unless $game_map.interpreter.running?
  end
end

#==============================================================================
# ** StealthBanner - pop-up that fades out after ~2.5 seconds
#    (below the God Mode and One-Hit Kill banners)
#==============================================================================
module StealthBanner
  WIDTH  = 420
  HEIGHT = 44
  Y      = 164
  FRAMES = 150

  def self.show(text, color)
    @text, @color, @timer = text, color, FRAMES
    @drawn = false
  end

  def self.update
    return unless @timer && @timer > 0
    if @sprite.nil? || @sprite.disposed?
      @sprite = Sprite.new
      @sprite.bitmap = Bitmap.new(WIDTH, HEIGHT)
      @sprite.z = 10000
      @drawn = false
    end
    unless @drawn
      b = @sprite.bitmap
      b.clear
      b.fill_rect(0, 0, WIDTH, HEIGHT, Color.new(0, 0, 0, 180))
      b.font.size = 26
      b.font.bold = true
      b.font.outline = true
      b.font.out_color = Color.new(0, 0, 0, 230)
      b.font.color = @color
      b.draw_text(0, 0, WIDTH, HEIGHT, @text, 1)
      @sprite.x = (Graphics.width - WIDTH) / 2
      @sprite.y = Y
      @drawn = true
    end
    @timer -= 1
    @sprite.opacity = [255, @timer * 9].min
    @sprite.visible = @timer > 0
  end
end

#==============================================================================
# ** Hooks: key check every input frame, banner every frame
#==============================================================================
class << Input
  alias stealthmode_input_update update
  def update
    stealthmode_input_update
    StealthMode.poll_key rescue nil
  end
end

class << Graphics
  alias stealthmode_graphics_update update
  def update
    StealthBanner.update rescue nil
    stealthmode_graphics_update
  end
end
