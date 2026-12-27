#==============================================================================
# ** Sin & Quest Tracker                      BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Press Shift+F3 on the map for a screen with:
#    - your Sins, deaths, and how many princesses you've dealt with
#    - Warnings: things you're about to lose for good, and how to avoid it
#    - Princesses: which ones you've beaten or made a covenant with
#    - Companions: who is with you, who you can still find, who is lost
#
#    A short banner also tells you on the map when a warning turns urgent,
#    meaning your very next steps could cause it.
#
#    It only reads your progress. It never changes anything.
#
#  SPOILERS
#    The Companions and Warnings tabs name characters and quests you may
#    not have reached yet.
#
#  CONTROLS
#    Left/Right tab    Up/Down pick a line (details at the bottom)    Esc close
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module QuestTracker
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  OPEN_KEY = 0x72   # used with Shift (Windows key code); 0x72 = F3 (plain F3 is Item Giver)
  ALERTS   = true   # show a banner on the map when a warning turns urgent

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # Settings come from the Mod Menu when it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  #--------------------------------------------------------------------------
  # * The game's own progress
  #--------------------------------------------------------------------------
  def self.sw(id);  $game_switches[id];  end
  def self.var(id); $game_variables[id]; end
  def self.any?(ids); ids.any? { |i| sw(i) }; end

  def self.sins;       var(38); end   # カルマ
  def self.deaths;     var(39); end   # 死んだ回数
  def self.princesses; var(34); end   # 五魔姫
  def self.bosses;     var(11); end   # 進行度: major bosses beaten

  # [name, beaten switch, covenant switch, where]
  PRINCESSES = [
    ["Rapunzel",       178, 431, "The Summit of Gothel's Tower."],
    ["Princess Frog",  179, 434, "The Tainted Bog, past the Great Wilhelm Bridge."],
    ["Snow White",     176, 432, "The Basement of Snow White Castle."],
    ["Little Mermaid", 177, 433, "Atlantica. Needs the Invitation to Atlantica."],
    ["Cinderella",     180, 553, "The Lost Empire. Opens after four princesses."],
  ]

  def self.princess_state(row)
    return :beaten   if sw(row[1])
    return :covenant if sw(row[2])
    :open
  end

  # name, switch when they've joined, switches when they're lost for good,
  # switch when they're locked up, how to get them (two lines)
  Companion = Struct.new(:name, :joined, :lost, :jailed, :how)
  COMPANIONS = [
    Companion.new("Leaf",      16,  [],         nil, "The fairy who is with you from the start."),
    Companion.new("Dorothy",   111, [161],      189, "Witch's House. Ask to be her apprentice, then\nbeat her three servants for her."),
    Companion.new("Victoria",  122, [162],      191, "House of Truth in Rotten Burg. Talk to her, then\npay her 1,000 souls."),
    Companion.new("Elma",      118, [160, 119, 115, 116], 190, "Match Shop in Rotten Burg. Beat the Pied Piper\nbefore the fight in her shop."),
    Companion.new("Goose",     152, [159, 150], 192, "Behemoth Ranch. Free her with a Master Key.\nLater she robs you: see Warnings."),
    Companion.new("Jeanne",    212, [211, 188], 210, "Keto in the Skeleton Maze revives her, for\nJeanne's Ashes and Kraken's Tentacle."),
    Companion.new("Catherine", 214, [158, 182], 194, "Save her in the Skeleton Maze, then bring Jeanne\nto her in the Cathedral."),
    Companion.new("Elisabeth", 156, [164, 407], 193, "Return her ring, then choose \"There's no need\"\nwhen she offers a reward."),
    Companion.new("Miranda",   217, [219],      216, "Hunts you in the Tainted Bog once you have 5 Sins.\nBeat her and ask her to join."),
    Companion.new("Red Hood",  408, [309],      nil, "Red Hood's House. Beat the One Who Observes at\nthe Observed River first."),
  ]

  def self.companion(name); COMPANIONS.find { |c| c.name == name }; end

  # :lost, :jailed, :joined or :open
  def self.companion_state(c)
    return :jailed if c.jailed && sw(c.jailed) && !kill_switch?(c)
    return :lost   if any?(c.lost) && !waiting?(c)
    return :joined if sw(c.joined)
    closed?(c) ? :lost : :open
  end

  # Victoria, found dead because of a deadline: No Deadlines brings her back.
  def self.waiting?(c); c.name == "Victoria" && !sw(c.joined) && !deadlines?; end

  # Killed after being locked up.
  def self.kill_switch?(c); c.lost[0] && sw(c.lost[0]); end

  # With the Loyal Companions mod on, 10 Sins or a robbery loses nobody.
  def self.loyal?; defined?(LoyalCompanions) && LoyalCompanions.opt(:ENABLED); end

  # Quests that close by themselves once four princesses are dealt with, and so on.
  # With the No Deadlines mod on, getting far in the story loses nobody.
  def self.deadlines?; !(defined?(NoDeadlines) && NoDeadlines.opt(:ENABLED)); end

  def self.closed?(c)
    case c.name
    when "Elma"      then deadlines? && princesses >= 4
    when "Goose"     then deadlines? && bosses >= 4 && !any?([124, 125])
    when "Jeanne"    then !sw(207) && (sw(206) || (deadlines? && princesses >= 4))
    when "Catherine" then (deadlines? && sw(204)) || companion_state(companion("Jeanne")) == :lost
    when "Elisabeth" then sw(157)
    else false
    end
  end

  def self.open?(name);   companion_state(companion(name)) == :open;   end
  def self.joined?(name); companion_state(companion(name)) == :joined; end

  #--------------------------------------------------------------------------
  # * Points of no return: title, details, shown?, urgent?
  #--------------------------------------------------------------------------
  Warning = Struct.new(:id, :title, :text, :shown, :urgent)
  WARNINGS = [
    Warning.new(:victoria1, "Victoria: before Fort Ivern",
      "Entering Fort Ivern without beating the Iron King\nloses her. He's in the House of Truth, as she is.",
      lambda { deadlines? && open?("Victoria") && !sw(42) }, lambda { bosses >= 1 }),
    Warning.new(:victoria2, "Victoria: before the Knight in Armor",
      "Beating him in Fort Ivern loses her. Recruit her\nin the House of Truth first.",
      lambda { deadlines? && open?("Victoria") && sw(42) }, lambda { true }),
    Warning.new(:goose1, "Goose: before your 4th major boss",
      "After four she turns into a beast. Free her with a\nMaster Key at the Behemoth Ranch.",
      lambda { deadlines? && open?("Goose") && !any?([124, 125]) }, lambda { bosses == 3 }),
    Warning.new(:goose2, "Goose: don't forgive her",
      "She's in the Abandoned Tent. Pick \"Don't forgive\"\nevery time, then ask her to stay.",
      lambda { !loyal? && open?("Goose") && sw(149) }, lambda { true }),
    Warning.new(:elma1, "Elma: beat the Pied Piper first",
      "The Match Shop fight starts on a visit after the\nKnight in Armor. If the Piper lives, she dies.",
      lambda { open?("Elma") && !sw(73) }, lambda { sw(46) && sw(106) }),
    Warning.new(:elma2, "Elma: before the 4th princess",
      "Win the fight in her Match Shop before dealing\nwith four princesses, or she turns into a beast.",
      lambda { deadlines? && open?("Elma") && sw(73) }, lambda { princesses == 3 }),
    Warning.new(:jeanne1, "Jeanne: before the 4th princess",
      "Keto leaves the Skeleton Maze after four. Bring him\nJeanne's Ashes and Kraken's Tentacle.",
      lambda { deadlines? && open?("Jeanne") && !sw(207) }, lambda { princesses == 3 }),
    Warning.new(:catherine1, "Catherine: before the 4th princess",
      "Once Jeanne is with you, take her to Catherine in\nthe Cathedral. After four it's too late.",
      lambda { deadlines? && open?("Catherine") && any?([197, 200]) }, lambda { princesses == 3 }),
    Warning.new(:catherine2, "Catherine: stay under 10 Sins",
      "At 10 or more, warping to the Holy Forest loses\nher. Ezwald removes Sins for 5,000 souls each.",
      lambda { !loyal? && joined?("Catherine") }, lambda { sins >= 8 }),
    Warning.new(:jeanne2, "Jeanne: stay under 10 Sins",
      "At 10 or more, talking to her in the Holy Forest\nturns her into a beast. See Ezwald first.",
      lambda { !loyal? && joined?("Jeanne") }, lambda { sins >= 8 }),
    Warning.new(:elisabeth1, "Elisabeth: how you answer her",
      "She's offering a reward. She only joins you if you\nanswer \"There's no need\".",
      lambda { open?("Elisabeth") && sw(155) }, lambda { true }),
    Warning.new(:elisabeth2, "Elisabeth: Red Hood's question",
      "When Red Hood asks about her mother, answer\n\"Ignore her\". \"Try talking\" loses Elisabeth.",
      lambda { joined?("Red Hood") && !sw(404) && elisabeth_safe? }, lambda { true }),
    Warning.new(:elisabeth3, "Elisabeth: don't warp to Holy Forest",
      "You told Red Hood to try talking. The next bonfire\nwarp to the Holy Forest loses Elisabeth.",
      lambda { sw(403) && elisabeth_safe? }, lambda { true }),
    Warning.new(:mermaid, "Little Mermaid: the price",
      "Her covenant costs a level 99 companion. All die\nexcept Leaf, who only drops to level 1.",
      lambda { !any?([177, 433]) && princesses >= 1 }, lambda { false }),
    Warning.new(:sin5, "Sins: 5 brings hunters",
      "At 5 Sins the Black Knight hunts you in many areas,\nand Miranda does in the Tainted Bog.",
      lambda { sins.between?(3, 4) }, lambda { false }),
  ]

  def self.elisabeth_safe?; !any?([164, 193, 407]); end

  # The warnings that count right now, urgent ones first: [warning, urgent?]
  def self.warnings
    rows = WARNINGS.select { |w| w.shown.call }.map { |w| [w, w.urgent.call] }
    rows.select { |r| r[1] } + rows.reject { |r| r[1] }
  end

  #--------------------------------------------------------------------------
  # * Lines for each tab: [text, state text, colour, details]
  #--------------------------------------------------------------------------
  TABS = [["Warnings", :warnings], ["Princesses", :princesses], ["Companions", :companions]]

  STATES = {
    :beaten   => ["Beaten",    :good],  :covenant => ["Covenant",  :good],
    :joined   => ["With you",  :good],  :open     => ["Not yet",   :plain],
    :jailed   => ["Locked up", :bad],   :lost     => ["Lost",      :bad],
  }

  def self.rows(tab)
    case tab
    when :warnings
      list = warnings.map { |w, now| [w.title, now ? "Now!" : "Later", now ? :bad : :plain, w.text] }
      list.empty? ? [["Nothing is at risk right now", "", :good, "Check again after your next boss."]] : list
    when :princesses
      PRINCESSES.map { |p| text, color = STATES[princess_state(p)]; [p[0], text, color, p[3]] }
    when :companions
      COMPANIONS.map { |c| text, color = STATES[companion_state(c)]; [c.name, text, color, c.how] }
    end
  end

  #--------------------------------------------------------------------------
  # * Banner when a warning turns urgent. What's already urgent when a game
  #   is loaded or started doesn't pop up.
  #--------------------------------------------------------------------------
  def self.check_alerts
    now = warnings.select { |r| r[1] }.map { |r| r[0] }
    fresh = @known ? now.reject { |w| @known.include?(w.id) } : []
    @known = now.map(&:id)
    QuestBanner.show("! " + fresh[0].title) if fresh[0] && opt(:ALERTS)
  end

  def self.forget_alerts; @known = nil; end

  #--------------------------------------------------------------------------
  # * Hotkey (only while the game window is focused)
  #--------------------------------------------------------------------------
  GetAsyncKeyState    = Win32API.new('user32', 'GetAsyncKeyState', 'i', 'i')
  GetForegroundWindow = Win32API.new('user32', 'GetForegroundWindow', '', 'i')
  GAME_HWND = Win32API.new('user32', 'FindWindowA', 'pp', 'i').call('RGSS Player', 0)

  def self.poll_key
    down = (GetAsyncKeyState.call(OPEN_KEY) & 0x8000) != 0
    down &&= (GetAsyncKeyState.call(0x10) & 0x8000) != 0   # with Shift
    down &&= (GAME_HWND == 0 || GetForegroundWindow.call == GAME_HWND)
    @requested = true if down && !@was_down && SceneManager.scene.is_a?(Scene_Map)   # only on the map, so a press elsewhere isn't saved up for later
    @was_down = down
  end

  def self.requested?;    @requested;         end
  def self.clear_request; @requested = false; end
end

#==============================================================================
# ** QuestBanner - a warning at the top of the map for about 4 seconds
#==============================================================================
module QuestBanner
  WIDTH, HEIGHT, Y, FRAMES = 520, 40, 12, 240

  def self.show(text)
    @text, @timer, @drawn = text, FRAMES, false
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
      b.fill_rect(0, 0, WIDTH, HEIGHT, Color.new(0, 0, 0, 190))
      b.font.size = 22
      b.font.outline = true
      b.font.out_color = Color.new(0, 0, 0, 230)
      b.font.color = Color.new(255, 190, 90)
      b.draw_text(8, 0, WIDTH - 16, HEIGHT, @text, 1)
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
# ** Window_QuestSummary - Sins, deaths, princesses
#==============================================================================
class Window_QuestSummary < Window_Base
  def initialize
    super(0, 0, Graphics.width, fitting_height(1))
    w = contents_width / 3
    [["Sins", QuestTracker.sins], ["Deaths", QuestTracker.deaths],
     ["Princesses", "#{QuestTracker.princesses} / 5"]].each_with_index do |(label, value), i|
      change_color(system_color)
      draw_text(i * w, 0, w - 16, line_height, label)
      change_color(normal_color)
      draw_text(i * w, 0, w - 16, line_height, value.to_s, 2)
    end
  end
end

#==============================================================================
# ** Window_QuestTabs
#==============================================================================
class Window_QuestTabs < Window_HorzCommand
  def window_width; Graphics.width; end
  def col_max;      QuestTracker::TABS.size; end

  def make_command_list
    QuestTracker::TABS.each { |label, sym| add_command(label, sym) }
  end

  # Up/Down belong to the list below.
  def cursor_down(wrap = false); end
  def cursor_up(wrap = false);   end
  def process_handling;          end   # nor Enter: there's nothing to open
end

#==============================================================================
# ** Window_QuestList
#==============================================================================
class Window_QuestList < Window_Selectable
  attr_reader :tab

  def initialize(y, height)
    @rows = []
    super(0, y, Graphics.width, height)
  end

  def tab=(tab)
    return if @tab == tab
    @tab  = tab
    @rows = QuestTracker.rows(tab)
    create_contents
    refresh
    self.oy = 0
    select(0)
  end

  def item_max; @rows ? @rows.size : 0; end

  COLORS = { :good => [140, 220, 150], :bad => [255, 140, 120] }

  def draw_item(index)
    text, state, color, _ = @rows[index]
    rect = item_rect_for_text(index)
    change_color(normal_color)
    draw_text(rect.x, rect.y, rect.width - 104, rect.height, text)
    change_color(Color.new(*COLORS[color])) if COLORS[color]
    draw_text(rect, state, 2)
    change_color(normal_color)
  end

  def update_help
    row = @rows[index]
    @help_window.set_text(row ? row[3] : "")
  end

  # Left/Right belong to the tabs above.
  def cursor_right(wrap = false); end
  def cursor_left(wrap = false);  end
end

#==============================================================================
# ** Scene_QuestTracker
#==============================================================================
class Scene_QuestTracker < Scene_MenuBase
  def start
    super
    @summary_window = Window_QuestSummary.new
    @summary_window.viewport = @viewport
    @tabs_window = Window_QuestTabs.new(0, @summary_window.height)
    @tabs_window.viewport = @viewport
    @help_window = Window_Help.new
    @help_window.viewport = @viewport
    @help_window.y = Graphics.height - @help_window.height
    y = @tabs_window.y + @tabs_window.height
    @list_window = Window_QuestList.new(y, @help_window.y - y)
    @list_window.viewport = @viewport
    @list_window.help_window = @help_window
    @list_window.set_handler(:cancel, method(:return_scene))
    @list_window.tab = @tabs_window.current_symbol
    @list_window.activate
  end

  def update
    super
    @list_window.tab = @tabs_window.current_symbol
  end
end

#==============================================================================
# ** Hooks
#==============================================================================
class << Input
  alias questtracker_input_update update
  def update
    questtracker_input_update
    QuestTracker.poll_key rescue nil
  end
end

class << Graphics
  alias questtracker_graphics_update update
  def update
    QuestBanner.update rescue nil
    questtracker_graphics_update
  end
end

class << DataManager
  alias questtracker_create_game_objects create_game_objects
  def create_game_objects
    questtracker_create_game_objects
    QuestTracker.forget_alerts
  end

  alias questtracker_extract_save_contents extract_save_contents
  def extract_save_contents(contents)
    questtracker_extract_save_contents(contents)
    QuestTracker.forget_alerts
  end
end

class Scene_Map < Scene_Base
  alias questtracker_update update
  def update
    questtracker_update
    questtracker_check_open
    QuestTracker.check_alerts if Graphics.frame_count % 30 == 0 && !$game_map.interpreter.running?
  end

  def questtracker_check_open
    return unless QuestTracker.requested?
    return if scene_changing?
    if $game_map.interpreter.running? || $game_message.busy?
      QuestTracker.clear_request      # not during cutscenes / events
      return
    end
    return if $game_player.moving?    # wait until the step finishes
    QuestTracker.clear_request
    Sound.play_ok
    SceneManager.call(Scene_QuestTracker)
  end
end
