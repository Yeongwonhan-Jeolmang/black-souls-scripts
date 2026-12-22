#==============================================================================
# ** Bonfire Teleport                         BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Press F11 on the map to open a list of the bonfires you've lit and
#    travel straight to one, without walking to a bonfire first.
#
#    The list is the game's own: a bonfire only shows up if "Warp" at a
#    bonfire would offer it. Travelling runs the game's own warp steps for
#    that bonfire, so music, weather and screen tint are set the way the
#    game does it, and story steps tied to a warp still happen.
#
#    The first line, "Rest here", heals your party, cures them and refills
#    your flasks wherever you are.
#
#  GOOD TO KNOW
#    - The bonfire you travel to becomes your respawn point, as with the
#      game's own warp.
#    - Travelling itself doesn't heal you or refill your flasks. "Rest
#      here" does, without changing your respawn point.
#
#    It won't open during cutscenes, events or messages, or when the game
#    has the menu disabled. While riding a vehicle, and in the prologue,
#    the endings, the two closed final routes and a few scripted rooms, you
#    can rest but not travel, so it can't break you out of them.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module BonfireTeleport
  #============================================================================
  # SETTINGS  (the Mod Menu can also change ALLOW_REST in-game)
  #============================================================================

  OPEN_KEY   = 0x7A  # key that opens the list (Windows key code); 0x7A = F11
  ALLOW_REST = true  # show "Rest here" at the top of the list

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # The game's own events:
  #   1 篝火          resting at a bonfire, with every warp inside it
  #   8 篝火転送      fills the warp list: one switch and one item per bonfire
  #   9 篝火転送減らす  tidies up after the list
  REST_EVENT, LIST_EVENT, TIDY_EVENT = 1, 8, 9
  CHOSEN_VARIABLE = 33   # the bonfire picked from the game's list

  # Story routes you can't leave, and their bonfires don't offer Warp:
  #   183 裏ルート突入   558 Ｄルート突入
  BLOCK_SWITCHES = [183, 558]

  # Areas it stays closed in, with every map filed under them:
  #   7 the prologue   121 endings   126 C route   145 D route
  BLOCK_AREAS = [7, 121, 126, 145]
  # Single maps: debug room, dark space, Room of Reminiscence, hotel event,
  # Trial Battle, scripted bedrooms.
  BLOCK_MAPS  = [29, 110, 112, 120, 139, 140, 141, 144, 149, 150]

  # Flask item => the variable with how many a bonfire gives you.
  FLASKS = { 1 => 1, 2 => 2 }

  # Settings come from the Mod Menu when it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  Destination = Struct.new(:name, :map_id, :list)

  #--------------------------------------------------------------------------
  # * Lit bonfires, in the game's own order
  #--------------------------------------------------------------------------
  def self.destinations
    lit_item_ids.map { |id|
      list = warp_commands(id)
      move = list && list.find { |c| c.code == 201 && c.parameters[0] == 0 }
      move && Destination.new($data_items[id].name, move.parameters[1], list)
    }.compact
  end

  # Common event 8 is a row of "if switch X is on, add item Y".
  def self.lit_item_ids
    ids = []
    lit = false
    event_list(LIST_EVENT).each do |c|
      if c.code == 111
        lit = c.parameters[0] == 0 && $game_switches[c.parameters[1]] == (c.parameters[2] == 0)
      elsif c.code == 412
        lit = false
      elsif c.code == 126 && lit
        ids << c.parameters[0]
      end
    end
    ids
  end

  # The steps common event 1 runs after you answer "Yes" to that bonfire,
  # moved out to the top level so they can run on their own.
  def self.warp_commands(item_id)
    list  = event_list(REST_EVENT)
    start = list.index { |c| c.code == 111 && c.parameters[0] == 1 && c.parameters[1] == CHOSEN_VARIABLE &&
                             c.parameters[2] == 0 && c.parameters[3] == item_id }
    return nil unless start
    depth = list[start].indent + 1
    yes   = (start...list.size).find { |i| list[i].code == 402 && list[i].indent == depth && list[i].parameters[0] == 0 }
    return nil unless yes
    steps = []
    list[(yes + 1)..-1].each do |c|
      break if c.indent <= depth
      steps << RPG::EventCommand.new(c.code, c.indent - depth - 1, c.parameters)
    end
    steps.pop while !steps.empty? && steps.last.code == 0 && steps.last.indent == 0
    steps
  end

  def self.event_list(id)
    ce = $data_common_events[id]
    ce ? ce.list : []
  end

  #--------------------------------------------------------------------------
  # * When it's safe to open
  #--------------------------------------------------------------------------
  def self.busy?
    $game_map.interpreter.running? || $game_message.busy? || $game_system.menu_disabled
  end

  # No travelling from here.
  def self.blocked?
    return true if busy?
    return true if $game_player.vehicle
    return true if BLOCK_SWITCHES.any? { |id| $game_switches[id] }
    blocked_map?($game_map.map_id)
  end

  def self.blocked_map?(map_id)
    return true if BLOCK_MAPS.include?(map_id)
    20.times do                               # up through the map list
      return true if BLOCK_AREAS.include?(map_id)
      info = $data_mapinfos[map_id]
      return false unless info && info.parent_id > 0
      map_id = info.parent_id
    end
    false
  end

  def self.rest?
    !busy? && opt(:ALLOW_REST)
  end

  # What the list shows here and now, or nil when there's nothing to open.
  def self.choices
    list = blocked? ? [] : destinations
    list.empty? && !rest? ? nil : list
  end

  #--------------------------------------------------------------------------
  # * Rest: heal and cure everyone, refill flasks (never takes any away)
  #--------------------------------------------------------------------------
  def self.rest
    $game_party.members.each { |actor| actor.recover_all }
    FLASKS.each do |id, var|
      missing = $game_variables[var] - $game_party.item_number($data_items[id])
      $game_party.gain_item($data_items[id], missing) if missing > 0
    end
    RPG::SE.new("Fire6", 80, 70).play     # the bonfire's sound
  end

  #--------------------------------------------------------------------------
  # * Travel
  #--------------------------------------------------------------------------
  def self.travel(dest)
    $game_map.interpreter.setup(travel_commands(dest), 0)
  end

  def self.command(code, *parameters)
    RPG::EventCommand.new(code, 0, parameters)
  end

  # What leaving by bonfire or Homeward Bonedust also does, then the warp.
  # Switch values: 0 = ON, 1 = OFF.
  def self.travel_commands(dest)
    popups = $game_switches[22]               # the game's "item obtained" pop-ups
    list = [command(251),                     # stop sound effects
            command(121, 30, 30, 1),          # 敵じゃんぷ出現: enemy ambush over
            command(117, 43),                 # get off Fluffy
            command(121, 72, 72, 1)]          # 見えざる使用中: Unseen Powder wears off
    list << command(121, 22, 22, 1) if popups
    # Battle music back to normal, invaders gone. (The game does this after
    # the warp; before it, Wonderland keeps its own battle music.)
    list += event_list(TIDY_EVENT).select { |c| c.code == 132 || c.code == 121 }
    list += dest.list
    list << command(121, 22, 22, 0) if popups
    list << command(121, 125, 125, 0) if $game_switches[124]   # as Homeward Bonedust: rescued Goose moves to Holy Forest
    list << command(0)
  end

  #--------------------------------------------------------------------------
  # * Hotkey (only while the game window is focused)
  #--------------------------------------------------------------------------
  GetAsyncKeyState    = Win32API.new('user32', 'GetAsyncKeyState', 'i', 'i')
  GetForegroundWindow = Win32API.new('user32', 'GetForegroundWindow', '', 'i')
  GAME_HWND = Win32API.new('user32', 'FindWindowA', 'pp', 'i').call('RGSS Player', 0)

  def self.poll_key
    down = (GetAsyncKeyState.call(OPEN_KEY) & 0x8000) != 0
    down &&= (GetAsyncKeyState.call(0x10) & 0x8000) == 0   # Shift+key belongs to another mod
    down &&= (GAME_HWND == 0 || GetForegroundWindow.call == GAME_HWND)
    @requested = true if down && !@was_down && SceneManager.scene.is_a?(Scene_Map)   # only on the map, so a press elsewhere isn't saved up for later
    @was_down = down
  end

  def self.requested?;    @requested;         end
  def self.clear_request; @requested = false; end
end

#==============================================================================
# ** Window_BonfireList
#==============================================================================
class Window_BonfireList < Window_Command
  def initialize(destinations)
    @destinations = destinations
    super(0, 0)
    self.x = (Graphics.width - width) / 2
    self.y = (Graphics.height - height) / 2 + 24
  end

  def window_width
    360
  end

  def window_height
    rows = (Graphics.height - 120 - standard_padding * 2) / line_height   # whole rows only
    fitting_height([[@destinations.size + (BonfireTeleport.rest? ? 1 : 0), rows].min, 1].max)
  end

  def make_command_list
    add_command("Rest here", :rest) if BonfireTeleport.rest?
    @destinations.each do |d|
      here = (d.map_id == $game_map.map_id) ? "  (here)" : ""
      add_command(d.name + here, :travel, true, d)
    end
  end
end

#==============================================================================
# ** Scene_BonfireTeleport
#==============================================================================
class Scene_BonfireTeleport < Scene_MenuBase
  def prepare(destinations)
    @destinations = destinations
  end

  def start
    super
    @help_window = Window_Help.new(1)
    @help_window.viewport = @viewport
    @help_window.set_text(@destinations.empty? ? "No bonfire to travel to right now" : "Travel to a bonfire (#{@destinations.size} lit)")
    @list_window = Window_BonfireList.new(@destinations)
    @list_window.viewport = @viewport
    @list_window.set_handler(:travel, method(:on_travel))
    @list_window.set_handler(:rest,   method(:on_rest))
    @list_window.set_handler(:cancel, method(:return_scene))
  end

  def on_rest
    BonfireTeleport.rest
    @help_window.set_text("Rested: healed, and flasks refilled")
    @list_window.activate
  end

  def on_travel
    BonfireTeleport.travel(@list_window.current_ext)
    return_scene
  end
end

#==============================================================================
# ** Hooks
#==============================================================================
class << Input
  alias bonfiretp_input_update update
  def update
    bonfiretp_input_update
    BonfireTeleport.poll_key rescue nil
  end
end

class Scene_Map < Scene_Base
  alias bonfiretp_update update
  def update
    bonfiretp_update
    bonfiretp_check_open
  end

  def bonfiretp_check_open
    return unless BonfireTeleport.requested?
    return if scene_changing?
    return if $game_player.moving?    # wait until the step finishes
    BonfireTeleport.clear_request
    destinations = BonfireTeleport.choices
    unless destinations
      Sound.play_buzzer
      return
    end
    Sound.play_ok
    SceneManager.call(Scene_BonfireTeleport)
    SceneManager.scene.prepare(destinations)
  end
end
