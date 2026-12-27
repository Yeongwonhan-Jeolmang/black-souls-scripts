#==============================================================================
# ** Ending Tracker                           BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Press Shift+F7 on the map for a list of all 14 endings: A, B, C, D
#    and one for each of the ten companions. Pick one to see what it needs,
#    what you're still missing, and whether you've locked yourself out.
#
#      Ready   go and get it now
#      Open    still possible
#      Closed  something it needs is lost until New Game Plus
#      Done    C or D, once you've finished it
#      A tick next to the name means the game remembers you've had it.
#      (It keeps no record of ending B.)
#
#  GOOD TO KNOW
#    It checks the same switches the game itself checks. It never changes
#    anything.
#
#  SPOILERS
#    It names companions and bosses you may not have reached yet.
#
#  CONTROLS
#    Up/Down pick an ending    Esc close
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module EndingTracker
  #============================================================================
  # SETTINGS
  #============================================================================

  OPEN_KEY  = 0x76   # used with Shift (Windows key code); 0x76 = F7 (plain F7 is God Mode)

  DONE_MARK = "●"    # done
  TODO_MARK = "○"    # not yet
  LOST_MARK = "×"    # can't be done any more

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  def self.sw(id);  $game_switches[id];  end
  def self.var(id); $game_variables[id]; end
  def self.any?(*ids); ids.any? { |i| sw(i) }; end

  CINDERELLA = 180   # beaten
  SINS       = 38
  PRINCESSES = 34
  BOSSES     = 11
  SHELVED    = 46    # fairy tales on the library's shelves
  REQUEST    = 66    # how far along Baphomet's requests are
  LEAFS_RING = 131

  # name, actor, switch when they're with you, switches when they're lost,
  # switch when they're locked up (for good), switch for their ending seen,
  # needed for ending A?
  Companion = Struct.new(:name, :actor, :joined, :lost, :jailed, :seen, :for_a)
  COMPANIONS = [
    Companion.new("Leaf",      13, nil, [],         nil, 511, false),
    Companion.new("Dorothy",   19, 111, [161],      189, 524, true),
    Companion.new("Victoria",  18, 122, [162],      191, 518, true),
    Companion.new("Elma",      21, 118, [160],      190, 513, true),
    Companion.new("Goose",     17, 152, [159],      192, 526, true),
    Companion.new("Jeanne",    12, 212, [211, 188], 210, 515, true),
    Companion.new("Catherine", 16, 214, [158, 182], 194, 516, true),
    Companion.new("Elisabeth", 28, 156, [164, 407], 193, 528, true),
    Companion.new("Miranda",   15, 217, [219],      216, 522, true),
    Companion.new("Red Hood",  20, 408, [309],      nil, 520, false),
  ]

  # true with you, false not yet, :lost for good
  def self.companion(c)
    return :lost if any?(*c.lost) && !(c.name == "Victoria" && !sw(c.joined) && !deadlines?)
    return true  if c.joined.nil? || sw(c.joined)
    (c.jailed && sw(c.jailed)) || missed?(c.name) ? :lost : false
  end

  # With the No Deadlines mod on, getting far in the story loses nobody.
  def self.deadlines?; !(defined?(NoDeadlines) && NoDeadlines.opt(:ENABLED)); end

  # Ways to miss someone who hasn't joined yet.
  def self.missed?(name)
    case name
    when "Elma"      then any?(119, 115, 116) || (deadlines? && var(PRINCESSES) >= 4)
    when "Goose"     then sw(150) || (deadlines? && var(BOSSES) >= 4 && !any?(124, 125))
    when "Jeanne"    then !sw(207) && (sw(206) || (deadlines? && var(PRINCESSES) >= 4))
    when "Catherine" then (deadlines? && sw(204)) || companion(COMPANIONS.find { |c| c.name == "Jeanne" }) == :lost
    when "Elisabeth" then sw(157)
    else false
    end
  end

  # Endings, in the order they're listed: [name, page, seen?]
  def self.endings
    [["Ending A", :a, sw(492)], ["Ending B", :b, false], ["Ending C", :c, sw(304)], ["Ending D", :d, sw(530)]] +
      COMPANIONS.map { |c| [c.name, c, sw(c.seen)] }
  end

  # What one ending needs: lines of [mark, text]. The mark is true (done),
  # false (not yet), :lost, or nil for a plain note.
  def self.lines(page)
    case page
    when :a then lines_a
    when :b then lines_b
    when :c then lines_c
    when :d then lines_d
    else lines_companion(page)
    end
  end

  # :ready, :open, :closed, or :done for C and D once they're over
  def self.state(page)
    return :done if (page == :c && sw(304)) || (page == :d && sw(530))
    return route if page == :c && route
    marks = lines(page).map { |l| l[0] }
    return :closed if marks.include?(:lost)
    marks.include?(false) ? :open : :ready
  end

  # Past the lever there's no way back until ending C is over.
  def self.route
    sw(183) && !sw(304) ? :ready : nil
  end

  def self.fog; [sw(CINDERELLA), "Cinderella beaten"]; end

  def self.lines_a
    sins = var(SINS)
    list = [on_the_way, fog]
    COMPANIONS.select { |c| c.for_a }.each { |c| list << [companion(c), companion_text(c)] }
    list << (sins == 0 ? [true, "No Sins"] : [sw(167) ? :lost : false, "No Sins (you have #{sins})"])
    list << [nil, sins > 0 ? (sw(167) ? "Ezwald could remove Sins, but he's dead." : "Ezwald removes a Sin for 5,000 souls.") : "Killing people adds Sins."]
    list << [nil, "Then touch the fog in the Queen's Chamber by yourself."]
    list.compact
  end

  def self.companion_text(c)
    case companion(c)
    when true  then "#{c.name} is with you"
    when false then "#{c.name} joins you"
    else            "#{c.name} is lost"
    end
  end

  def self.lines_b
    list = [on_the_way, fog]
    if state(:a) == :ready
      list << [:lost, "You'd get ending A instead"]
      list << [nil, "Everything for ending A is in place, so the fog gives you that one."]
    else
      list << [true, "Something for ending A is missing"]
      list << [nil, "Then touch the fog in the Queen's Chamber by yourself."]
    end
    list.compact
  end

  def self.lines_c
    shelved = var(SHELVED)
    [
      [shelved >= 24, "24 fairy tales on the shelves (#{[shelved, 24].min})"],
      [sw(438), "Talk to Alice in her library"],
      [shelved >= 32, "All 32 on the shelves (#{shelved})"],
      [sw(183), "Pull the lever behind the back door"],
      [sw(304), "Beat Mary Sue"],
      [nil, "The last 8 shelves are behind the library's back door. Seven of those tales need a companion to be lost, and one costs Alice."],
      [nil, "There's no way back after the lever, so save in a separate slot first."],
    ]
  end

  # Baphomet asks for four kills; the variable goes up by one when you
  # accept a request and again when you report back.
  REQUESTS = [["Pinocchio", 453, 2], ["Clock Croc", 543, 4], ["Nameless Demon", 494, 6], ["Prayer Master", 172, 8]]

  def self.lines_d
    step = var(REQUEST)
    sins = var(SINS)
    agreed = any?(558, 530)
    list = []
    list << [:lost, "Baphomet is dead"] if sw(557) && !sw(530)
    list << [agreed || step > 0 || sw(391), "Reach the Black Court (K'n-Yan)"]
    list << [agreed || sins < 5, "Fewer than 5 Sins (you have #{sins})"]
    REQUESTS.each_with_index do |(name, dead, reported), i|
      done = agreed || step >= reported
      text = "Request #{i + 1}: #{name}"
      text += " (report it)" if !done && sw(dead)
      list << [done, text]
    end
    list << [agreed, "Agree to her last wish"]
    list << [sw(530), "Rest at the bonfire there and win"]
    list << [nil, "With 5 Sins or more she attacks you, and beating her closes this ending."]
    list << [nil, "Once the Prayer Master is dead you can't level up any more, so level up first."]
    list
  end

  def self.lines_companion(c)
    level = $game_actors[c.actor].level
    list = [on_the_way, fog]
    list << [companion(c), companion_text(c)] unless c.name == "Leaf"
    list << [level >= 99, "#{c.name} at level 99 (now #{level})"]
    list << [nil, "Then touch the fog in the Queen's Chamber together, and choose #{c.name}."]
    if c.name == "Leaf"
      list << [nil, "It ends badly if you've been through ending C#{sw(451) ? ', which you have' : ''}."]
    else
      ring = $game_party.has_item?($data_armors[LEAFS_RING], true)
      list << [nil, "It ends badly if you carry Leaf's Ring#{ring ? ', which you do right now' : ''}."]
    end
    list.compact
  end

  # Nothing else can be reached while the route to ending C is running.
  def self.on_the_way
    route ? [:lost, "You're on the way to ending C"] : nil
  end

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
# ** Window_EndingList
#==============================================================================
class Window_EndingList < Window_Selectable
  WIDTH  = 226
  STATES = { :ready => ["Ready", [140, 220, 150]], :open => ["Open", nil], :closed => ["Closed", [255, 140, 120]],
             :done => ["Done", [140, 220, 150]] }

  def initialize(page_window)
    @endings = EndingTracker.endings
    @states  = @endings.map { |e| EndingTracker.state(e[1]) }
    super(0, 0, WIDTH, Graphics.height)
    @page_window = page_window
    refresh
    select(0)
  end

  def item_max; @endings ? @endings.size : 0; end

  def draw_item(index)
    name, _, seen = @endings[index]
    text, color = STATES[@states[index]]
    rect = item_rect_for_text(index)
    change_color(normal_color)
    draw_text(rect.x, rect.y, rect.width - 66, rect.height, seen ? "#{name} ✓" : name)
    change_color(Color.new(*color)) if color
    draw_text(rect, text, 2)
    change_color(normal_color)
  end

  def select(index)
    super
    return unless @page_window && index >= 0
    name, page, seen = @endings[index]
    @page_window.set(page.is_a?(Symbol) ? name : "#{name}'s ending", @states[index], seen, EndingTracker.lines(page))
  end
end

#==============================================================================
# ** Window_EndingPage - what the chosen ending needs
#==============================================================================
class Window_EndingPage < Window_Base
  HEADS = { :ready  => "Ready: go and get it.",
            :open   => "Still possible. Missing: ○",
            :closed => "Closed. The reason: ×",
            :done   => "You've already had this one." }

  def initialize
    x = Window_EndingList::WIDTH
    super(x, 0, Graphics.width - x, Graphics.height)
  end

  def set(title, state, seen, lines)
    contents.clear
    change_color(system_color)
    draw_text(0, 0, contents_width, line_height, title)
    draw_text(0, 0, contents_width, line_height, "Seen", 2) if seen
    _, color = Window_EndingList::STATES[state]
    change_color(color ? Color.new(*color) : normal_color)
    draw_text(0, line_height, contents_width, line_height, HEADS[state])
    y = line_height * 2 + 8
    noted = false
    contents.font.size = 20
    lines.each do |mark, text|
      if mark.nil? && !noted
        y += 8
        noted = true
      end
      wrap(mark, text).each do |line|
        draw_line(y, mark, line)
        y += line_height
      end
      y += 4 if mark.nil?
    end
    contents.font.size = Font.default_size
    change_color(normal_color)
  end

  # Notes run over as many lines as they need.
  def wrap(mark, text)
    return [text] unless mark.nil?
    text.split(" ").inject([""]) do |lines, word|
      longer = lines.last.empty? ? word : lines.last + " " + word
      if contents.text_size(longer).width <= contents_width - 12
        lines[0...-1] + [longer]
      else
        lines + [word]
      end
    end
  end

  def draw_line(y, mark, text)
    return draw_note(y, text) if mark.nil?
    change_color(mark == true ? Color.new(140, 220, 150) : mark == :lost ? Color.new(255, 140, 120) : normal_color)
    sign = mark == true ? EndingTracker::DONE_MARK : mark == :lost ? EndingTracker::LOST_MARK : EndingTracker::TODO_MARK
    draw_text(0, y, 24, line_height, sign)
    draw_text(26, y, contents_width - 26, line_height, text)
  end

  def draw_note(y, text)
    change_color(Color.new(200, 200, 200))
    draw_text(0, y, contents_width, line_height, text)
  end
end

#==============================================================================
# ** Scene_EndingTracker
#==============================================================================
class Scene_EndingTracker < Scene_MenuBase
  def start
    super
    @page_window = Window_EndingPage.new
    @page_window.viewport = @viewport
    @list_window = Window_EndingList.new(@page_window)
    @list_window.viewport = @viewport
    @list_window.set_handler(:cancel, method(:return_scene))
    @list_window.activate
  end
end

#==============================================================================
# ** Hooks
#==============================================================================
class << Input
  alias endingtracker_input_update update
  def update
    endingtracker_input_update
    EndingTracker.poll_key rescue nil
  end
end

class Scene_Map < Scene_Base
  alias endingtracker_update update
  def update
    endingtracker_update
    endingtracker_check_open
  end

  def endingtracker_check_open
    return unless EndingTracker.requested?
    return if scene_changing?
    if $game_map.interpreter.running? || $game_message.busy?
      EndingTracker.clear_request   # not during cutscenes / events
      return
    end
    return if $game_player.moving?     # wait until the step finishes
    EndingTracker.clear_request
    Sound.play_ok
    SceneManager.call(Scene_EndingTracker)
  end
end
