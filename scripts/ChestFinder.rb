#==============================================================================
# ** Chest Finder                             BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    - Puts a bouncing arrow over every unopened chest (gold) and glowing
#      pickup (blue) on the map you're in.
#    - A small counter in the top right corner shows how many are left on
#      this map, and how far the nearest one is.
#    - Press F6 on the map for a list of every zone and how many chests
#      and pickups are still there.
#    - With the Route Finder mod, press Enter on the first row and it leads
#      you to the nearest one you're missing, or on a zone for the nearest
#      one in that zone. Press Enter there again to stop.
#
#  GOOD TO KNOW
#    A red arrow is a chest that's really a Mimic. It stops counting once
#    you've beaten it.
#
#    Some pickups only appear after something has happened in the story.
#    They aren't counted as left until they're really there.
#
#    It reads the game's own records, so things you picked up before
#    installing it are already ticked off. It never changes anything.
#
#  CONTROLS (in the list)
#    Up/Down scroll    Enter lead me there    Shift hide/show cleared zones
#    Esc close
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module ChestFinder
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  OPEN_KEY     = 0x75   # opens the zone list (Windows key code); 0x75 = F6
  SHOW_MARKS   = true   # arrows over chests and pickups
  SHOW_COUNTER = true   # the "Items left" counter
  SHOW_NEAREST = true   # the counter also says how far the nearest one is
  WARN_MIMICS  = true   # Mimics get a red arrow (false: they look like any chest)

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # Every chest and pickup in the game: map => [pickup events, chest events].
  # One is left out: a test pickup holding every item, in a corner of the
  # Holy Forest nobody can walk to.
  EVENTS = {
    1   => [[2], []],
    2   => [[2, 4, 9, 14, 15, 24], []],
    3   => [[2, 3, 6, 9], []],
    4   => [[7], []],
    5   => [[3, 5], [8]],
    6   => [[20, 21, 22, 23, 30], []],
    8   => [[44, 45, 47, 49, 50, 51, 52, 53, 54, 55, 56], [46, 48]],
    9   => [[18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 30, 31, 32, 33, 34, 35, 40], []],
    10  => [[12, 13, 14, 15, 16, 31, 36], []],
    11  => [[5, 6], [7]],
    12  => [[11, 12], []],
    13  => [[2], []],
    14  => [[4, 5, 17], []],
    15  => [[8], []],
    16  => [[3], []],
    17  => [[49, 50, 51, 52], [53]],
    18  => [[16, 17, 18, 20, 21], [19]],
    19  => [[25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 39, 40], [41]],
    20  => [[15, 16, 17, 18, 19, 20, 21, 22, 23, 24], []],
    21  => [[6, 8, 9, 10], []],
    22  => [[10, 11, 12, 21], [9]],
    23  => [[3, 4, 5, 6, 7, 10, 11, 12, 13, 14], [9]],
    25  => [[68, 69, 70, 71, 72, 73, 74, 75, 76, 78, 79, 80, 81, 83, 95, 97], [77]],
    27  => [[21, 22, 23, 24, 25, 26, 27, 31, 32, 39, 62, 66, 67, 68, 69, 91], [19, 63]],
    32  => [[8, 9], []],
    33  => [[8, 17], []],
    35  => [[20, 21, 22, 23, 24], []],
    36  => [[45, 46, 47, 48, 49], []],
    37  => [[40, 41, 42, 43, 44, 45, 46, 54], []],
    38  => [[11, 12, 13, 14, 15], []],
    40  => [[25, 26, 27, 28], []],
    41  => [[28, 29, 30, 31, 32, 33, 34, 40, 43], []],
    42  => [[7, 10], []],
    43  => [[6, 7, 8, 9, 10, 11, 12], []],
    45  => [[13], []],
    46  => [[4], []],
    47  => [[1, 4], []],
    48  => [[8, 9, 11], [13]],
    49  => [[49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 62, 63, 64, 65, 66, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 87, 93, 102], [60, 61, 86]],
    52  => [[17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 31, 32], []],
    53  => [[], [4]],
    54  => [[15, 16, 17], []],
    55  => [[], [5, 6, 7]],
    57  => [[13, 14, 15, 16, 17, 18], [19]],
    60  => [[6], [7]],
    62  => [[6, 7, 8, 9, 10, 11, 17, 20, 21], []],
    63  => [[13, 14, 15, 17, 24], [18, 19]],
    64  => [[10, 11], [12, 13]],
    65  => [[4, 5], []],
    66  => [[5], []],
    67  => [[25, 26, 28, 29, 30, 32, 50, 51, 52, 53, 54, 59, 67, 72, 73], [58]],
    68  => [[64], []],
    69  => [[6, 7, 8], []],
    70  => [[18, 19, 20, 21, 22, 23, 24, 25, 26, 27], []],
    71  => [[4], []],
    72  => [[16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 46], []],
    74  => [[4], []],
    75  => [[11, 12, 13, 20, 21], [14]],
    77  => [[5], []],
    78  => [[7, 8, 9, 10], []],
    79  => [[12], []],
    80  => [[], [2]],
    81  => [[9], []],
    82  => [[19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 38, 40, 63, 69, 70, 74], [39]],
    84  => [[5, 6, 7], []],
    87  => [[3, 11, 18], [2]],
    88  => [[72, 74, 80, 81, 82, 83, 84, 85, 86, 92], []],
    95  => [[80, 81, 82, 83, 84, 111], []],
    96  => [[17, 18], []],
    98  => [[4, 5, 15, 22, 24, 25], []],
    99  => [[16, 17, 18, 19], []],
    102 => [[], [11]],
    103 => [[13], []],
    108 => [[2, 3, 5, 32], []],
    114 => [[14, 15], []],
    115 => [[13, 14, 15, 16, 17, 18, 19], []],
    116 => [[19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29], []],
    117 => [[9], []],
    118 => [[], [2]],
    119 => [[8, 9], []],
    130 => [[78, 79, 80, 81, 82, 83, 84, 85], [77]],
    131 => [[16], []],
    134 => [[76, 79, 80, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 97], [82, 99]],
    136 => [[74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 93], []],
    137 => [[7, 8, 9], []],
    143 => [[], [2]],
    149 => [[3], []],
    150 => [[5], []],
  }

  # Chests that are Mimics.
  MIMICS = [[49, 61], [55, 5], [64, 13], [80, 2]]

  # Which ones you can't walk to, by the spot you come onto their map at. For
  # the Route Finder. The rest can be walked to from anywhere on their map.
  NO_WAY = {
    [82, 111, 24] => [69, 70],
    [82, 18, 5] => [69, 70],
    [82, 173, 80] => [69, 70],
    [22, 4, 60] => [10, 11, 12, 21],
    [22, 9, 29] => [9],
    [22, 28, 21] => [9],
    [27, 18, 6] => [21, 22, 23, 24, 25, 26, 27, 31, 32, 39, 62, 66, 67, 68, 69, 91, 19, 63],
    [27, 18, 1] => [21, 22, 23, 24, 25, 26, 27, 31, 32, 39, 62, 66, 67, 68, 69, 91, 19, 63],
    [48, 20, 24] => [8, 9, 11],
    [48, 20, 36] => [13],
    [48, 20, 30] => [13],
    [62, 42, 26] => [7, 8, 9, 11, 17, 20, 21],
    [62, 25, 46] => [6, 10],
    [62, 12, 5] => [6, 10],
    [62, 38, 5] => [6, 10],
    [64, 5, 38] => [13],
    [64, 28, 43] => [10, 11, 12],
    [64, 25, 8] => [10, 11, 12],
    [64, 25, 34] => [10, 11, 12],
    [57, 44, 13] => [15, 16, 18, 17, 19],
    [57, 80, 13] => [15, 16, 13, 14, 17, 19],
    [57, 13, 40] => [15, 16, 13, 14, 18, 19],
    [57, 36, 39] => [15, 16, 13, 14, 18, 17],
    [57, 41, 39] => [15, 16, 13, 14, 18, 17],
    [57, 11, 12] => [13, 14, 18, 17, 19],
    [79, 88, 32] => [12],
    [79, 84, 38] => [12],
    [77, 78, 138] => [5],
    [77, 73, 105] => [5],
    [71, 38, 19] => [4],
    [95, 30, 54] => [80],
    [95, 7, 16] => [80],
    [95, 30, 1] => [81, 82, 83, 84, 111],
    [95, 53, 16] => [81, 82, 83, 84, 111],
    [95, 26, 21] => [81, 82, 83, 84, 111],
  }

  # The ones that depend on the story: their event pages in order, as
  # [conditions, what the page is]. The last page whose conditions hold counts.
  SPECIAL = {
    [10, 36] => [[[], :left], [[[:self, "A"]], :done], [[[:item, 181]], :none]],
    [14, 17] => [[[[:sw, 182]], :left], [[[:self, "A"]], :done]],
    [20, 17] => [[[], :left], [[[:self, "A"]], :done], [[[:var, 65, 3]], :none]],
    [20, 18] => [[[], :left], [[[:self, "A"]], :done], [[[:var, 65, 3]], :none]],
    [20, 19] => [[[], :left], [[[:self, "A"]], :done], [[[:var, 65, 3]], :none]],
    [20, 20] => [[[], :left], [[[:self, "A"]], :done], [[[:var, 65, 3]], :none]],
    [20, 21] => [[[], :left], [[[:self, "A"]], :done], [[[:var, 65, 3]], :none]],
    [20, 22] => [[[], :left], [[[:self, "A"]], :done], [[[:var, 65, 3]], :none]],
    [20, 23] => [[[], :left], [[[:self, "A"]], :done], [[[:var, 65, 3]], :none]],
    [20, 24] => [[[], :left], [[[:self, "A"]], :done], [[[:var, 65, 3]], :none]],
    [21, 8] => [[[], :left], [[[:self, "A"]], :done], [[[:var, 65, 3]], :none]],
    [21, 9] => [[[], :left], [[[:self, "A"]], :done], [[[:var, 65, 3]], :none]],
    [21, 10] => [[[], :left], [[[:self, "A"]], :done], [[[:var, 65, 3]], :none]],
    [22, 21] => [[[[:sw, 545]], :left], [[[:sw, 550], [:sw, 549]], :left], [[[:sw, 548], [:var, 65, 8]], :left], [[[:self, "A"]], :done]],
    [25, 95] => [[[[:sw, 119]], :left], [[[:self, "A"]], :done]],
    [32, 8] => [[[[:sw, 116]], :left], [[[:self, "A"]], :done]],
    [63, 15] => [[[], :left], [[[:sw, 35]], :left], [[[:self, "A"]], :done]],
    [63, 19] => [[[], :none], [[[:sw, 35]], :left], [[[:self, "A"]], :done]],
    [66, 5] => [[[], :none], [[[:self, "B"]], :none], [[[:self, "C"]], :none], [[[:sw, 431]], :none], [[[:sw, 431], [:sw, 180]], :none], [[[:sw, 178]], :none], [[[:sw, 35]], :left], [[[:self, "A"]], :done]],
    [71, 4] => [[[], :left], [[[:sw, 34]], :done]],
    [74, 4] => [[[], :left], [[[:sw, 34]], :done]],
    [81, 9] => [[[[:sw, 61]], :left], [[[:self, "A"]], :done]],
    [88, 86] => [[[[:sw, 147]], :left], [[[:self, "A"]], :done]],
    [88, 92] => [[[[:sw, 428]], :left], [[[:self, "A"]], :done]],
    [98, 15] => [[[[:sw, 8]], :left], [[[:self, "A"]], :done]],
  }

  # [zone, its maps], roughly in the order you reach them. Maps you can only
  # walk through once (the prologue) still get arrows, but aren't listed.
  ZONES = [
    ["Holy Forest",               [10, 11, 13, 15]],
    ["Path to Lower Layer",       [14, 114]],
    ["Red Hood's House",          [1, 3, 5]],
    ["Forest of Abandoned",       [16, 18, 19, 20]],
    ["Witch's House",             [21, 22]],
    ["Rotten Burg",               [27, 149, 150]],
    ["House of Truth",            [33]],
    ["Match Shop",                [32]],
    ["Warehouse",                 [23]],
    ["Sewers",                    [25]],
    ["Behemoth Ranch",            [35, 36, 37, 38]],
    ["Bremen House",              [102]],
    ["Fort Ivern",                [6, 9]],
    ["Dungeon",                   [2]],
    ["Jacob's Disused Mine",      [40, 41, 42, 43, 108]],
    ["Valley Checkpoint",         [45, 46]],
    ["Underpass",                 [47]],
    ["Snow White Castle",         [48, 53, 54, 55]],
    ["Garden of Snow",            [52]],
    ["Helsa Desert",              [49]],
    ["Gothel's Tower",            [60, 62, 63, 64, 65, 66]],
    ["Graveyard Town Elixir",     [57, 67, 68]],
    ["Skeleton Maze",             [69, 70, 75, 119]],
    ["Empty Beach",               [71, 74]],
    ["Underwater City Atlantica", [72, 143]],
    ["Hotel Poseidon",            [77, 84]],
    ["Inside Mermaid",            [78]],
    ["Great Wilhelm Bridge",      [79]],
    ["Tainted Bog",               [82]],
    ["The Secret Garden",         [80, 81]],
    ["The Lost Empire",           [88, 95, 96]],
    ["Garden of Grief",           [87]],
    ["Subterranean Land K'n-Yan", [4, 8, 12, 17, 130]],
    ["Sea of Trash",              [115, 116, 117, 118]],
    ["Old Rotten Burg",           [131, 134]],
    ["Forest of Sabbath",         [136, 137]],
  ]

  # Settings come from the Mod Menu when it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  #--------------------------------------------------------------------------
  # * What's left
  #--------------------------------------------------------------------------
  def self.met?(map_id, event_id, cond)
    case cond[0]
    when :sw   then $game_switches[cond[1]]
    when :var  then $game_variables[cond[1]] >= cond[2]
    when :self then $game_self_switches[[map_id, event_id, cond[1]]]
    when :item then $game_party.has_item?($data_items[cond[1]])
    end
  end

  # :left   there to take right now
  # :done   taken
  # :later  not there yet
  # :gone   the story has removed it
  def self.state(map_id, event_id)
    pages = SPECIAL[[map_id, event_id]]
    return $game_self_switches[[map_id, event_id, "A"]] ? :done : :left unless pages
    i = (0...pages.size).to_a.reverse.find { |n| pages[n][0].all? { |c| met?(map_id, event_id, c) } }
    return pages[i][1] if i && pages[i][1] != :none
    return :done if $game_self_switches[[map_id, event_id, "A"]]
    last = (0...pages.size).select { |n| pages[n][1] == :left }.last
    i.nil? || i < last ? :later : :gone
  end

  def self.chest?(map_id, event_id); EVENTS[map_id][1].include?(event_id); end
  def self.mimic?(map_id, event_id); MIMICS.include?([map_id, event_id]); end
  def self.all_on(map_id); EVENTS[map_id] ? EVENTS[map_id][0] + EVENTS[map_id][1] : []; end
  def self.left_on(map_id); all_on(map_id).select { |e| state(map_id, e) == :left }; end

  # [name, left, total, chests left, still to come, are you there?] per zone.
  # What the story has removed isn't part of the total.
  Zone = Struct.new(:name, :left, :total, :chests, :later, :here)
  def self.zones
    ZONES.map do |name, maps|
      z = Zone.new(name, 0, 0, 0, 0, maps.include?($game_map.map_id))
      maps.each do |m|
        all_on(m).each do |e|
          s = state(m, e)
          next if s == :gone
          z.total += 1
          z.later += 1 if s == :later
          next unless s == :left
          z.left += 1
          z.chests += 1 if chest?(m, e)
        end
      end
      z
    end
  end

  #--------------------------------------------------------------------------
  # * The nearest one you're missing, for the Route Finder mod
  #--------------------------------------------------------------------------
  def self.guides?; defined?(RouteFinder) && RouteFinder.respond_to?(:leads_to_item?); end

  # Can it be walked to from the spot you came onto its map at?
  def self.no_way?(spot, event_id)
    l = NO_WAY[spot]
    !l.nil? && l.include?(event_id)
  end

  # A Route Finder target, or nil if there's no open way to any. A chest you
  # know to be a Mimic only comes up when nothing else is left.
  def self.nearest(maps = nil)
    maps ||= ZONES.map { |_, l| l }.flatten
    left = {}
    maps.each { |m| l = left_on(m); left[m] = l unless l.empty? }
    fakes = opt(:WARN_MIMICS) ? MIMICS : []
    safe  = {}
    left.each { |m, l| ok = l.reject { |e| fakes.include?([m, e]) }; safe[m] = ok unless ok.empty? }
    nearest_of(safe) || (safe == left ? nil : nearest_of(left))
  end

  def self.nearest_of(left)
    return nil if left.empty?
    map  = $game_map.map_id
    from = RouteFinder.origin
    from = nil unless from && from[0] == map
    here = (left[map] || []).reject { |e| from && no_way?(from, e) }
    return closest(map, here, [$game_player.x, $game_player.y]) unless here.empty?
    t    = [:items, left]
    path = RouteFinder.search(RouteFinder.from_here, t, true)
    spot = path ? RouteFinder.leads_to(path.last) : RouteFinder.bonfire_spot(t)
    spot && closest(spot[0], left[spot[0]].reject { |e| no_way?(spot, e) }, spot[1, 2])
  end

  def self.closest(map, list, from)
    events = map == $game_map.map_id ? $game_map.events : load_data(sprintf("Data/Map%03d.rvdata2", map)).events
    e = list.min_by { |id| (events[id].x - from[0]).abs + (events[id].y - from[1]).abs }
    [:item, map, e, events[e].x, events[e].y]
  end

  #--------------------------------------------------------------------------
  # * Hotkey (only while the game window is focused)
  #--------------------------------------------------------------------------
  GetAsyncKeyState    = Win32API.new('user32', 'GetAsyncKeyState', 'i', 'i')
  GetForegroundWindow = Win32API.new('user32', 'GetForegroundWindow', '', 'i')
  GAME_HWND = Win32API.new('user32', 'FindWindowA', 'pp', 'i').call('RGSS Player', 0)

  def self.poll_key
    down = (GetAsyncKeyState.call(OPEN_KEY) & 0x8000) != 0
    down &&= (GetAsyncKeyState.call(0x10) & 0x8000) == 0   # not with Shift
    down &&= (GAME_HWND == 0 || GetForegroundWindow.call == GAME_HWND)
    @requested = true if down && !@was_down && SceneManager.scene.is_a?(Scene_Map)   # only on the map, so a press elsewhere isn't saved up for later
    @was_down = down
  end

  def self.requested?;    @requested;         end
  def self.clear_request; @requested = false; end
end

#==============================================================================
# ** ChestMarks - the arrows and the counter on the map
#==============================================================================
class ChestMarks
  COLORS   = { :pickup => [130, 210, 255], :chest => [255, 215, 90], :mimic => [255, 95, 85] }
  Z        = 60    # over the map and its darkness, under message windows
  WIDTH    = 480
  RECHECK  = 15    # frames between looks at what's left
  ALL_DONE = 240   # frames "All found" stays up

  def initialize
    @arrows  = []
    @bitmaps = {}
    @frame   = 0
    @done    = 0
    @left    = []
  end

  def update
    @frame += 1
    if @map_id != $game_map.map_id
      @map_id = $game_map.map_id
      @total  = ChestFinder.all_on(@map_id).size
      @done   = 0
      @near   = nil
      look
      @done = ALL_DONE if @total > 0 && @left.empty?
    elsif @frame % RECHECK == 0
      had = !@left.empty?
      look
      @done = ALL_DONE if had && @left.empty?
    end
    @done -= 1 if @done > 0
    hide = $game_map.interpreter.running? || $game_message.busy?
    update_arrows(hide)
    update_counter(hide)
  end

  def look
    @left = ChestFinder.left_on(@map_id).map { |id| $game_map.events[id] }.compact
  end

  #--------------------------------------------------------------------------
  # * Arrows, only for what's on the screen
  #--------------------------------------------------------------------------
  def update_arrows(hide)
    n = 0
    if !hide && ChestFinder.opt(:SHOW_MARKS)
      bob = [0, 2, 4, 2][(@frame / 8) % 4]
      @left.each do |ev|
        x, y = ev.screen_x, ev.screen_y
        next if x < -16 || x > Graphics.width + 16 || y < 16 || y > Graphics.height + 32
        s = (@arrows[n] ||= new_sprite)
        s.bitmap  = arrow(kind(ev))
        s.x       = x - 9
        s.y       = [y - 46 - bob, 0].max
        s.visible = true
        n += 1
      end
    end
    (n...@arrows.size).each { |i| @arrows[i].visible = false }
  end

  def kind(ev)
    return :pickup unless ChestFinder.chest?(@map_id, ev.id)
    ChestFinder.mimic?(@map_id, ev.id) && ChestFinder.opt(:WARN_MIMICS) ? :mimic : :chest
  end

  def new_sprite
    s = Sprite.new
    s.z = Z
    s
  end

  # An 18x12 arrow pointing down, with a dark edge.
  def arrow(kind)
    @bitmaps[kind] ||= begin
      b = Bitmap.new(18, 12)
      dark  = Color.new(0, 0, 0, 220)
      color = Color.new(*COLORS[kind])
      9.times { |i| b.fill_rect(i, i + 1, 18 - i * 2, 2, dark) }
      b.fill_rect(0, 0, 18, 2, dark)
      7.times { |i| b.fill_rect(i + 2, i + 2, 14 - i * 2, 1, color) }
      b
    end
  end

  #--------------------------------------------------------------------------
  # * Counter
  #--------------------------------------------------------------------------
  def update_counter(hide)
    text = hide || !ChestFinder.opt(:SHOW_COUNTER) ? "" : counter_text
    return if text.empty? && @counter.nil?
    unless @counter
      @counter = new_sprite
      @counter.bitmap = Bitmap.new(WIDTH, 26)
      @counter.x = Graphics.width - WIDTH - 6
      @counter.y = 6
    end
    @counter.visible = !text.empty?
    return if text == @text || text.empty?
    @text = text
    b = @counter.bitmap
    b.clear
    b.font.size = 20
    w = [b.text_size(text).width + 16, WIDTH].min
    b.fill_rect(WIDTH - w, 0, w, 26, Color.new(0, 0, 0, 150))
    b.font.color = Color.new(255, 255, 255)
    b.draw_text(WIDTH - w + 6, 0, w - 12, 26, text, 1)
  end

  def counter_text
    return @done > 0 ? "All items found here" : "" if @left.empty?
    return "Items left: #{@left.size}" unless ChestFinder.opt(:SHOW_NEAREST)
    # Only worked out again when you've moved or it's time for another look.
    if @from_x != $game_player.x || @from_y != $game_player.y || @frame % RECHECK == 0 || @near.nil?
      @from_x, @from_y = $game_player.x, $game_player.y
      @near = "Items left: #{@left.size}   nearest #{distance}"
    end
    @near
  end

  # Steps from you to the nearest one: "12 right, 3 up".
  def distance
    dx, dy = @left.map { |ev| [wrap(ev.x - $game_player.x, $game_map.width,  $game_map.loop_horizontal?),
                               wrap(ev.y - $game_player.y, $game_map.height, $game_map.loop_vertical?)] }.min_by { |a, b| a.abs + b.abs }
    parts = []
    parts << "#{dx.abs} #{dx > 0 ? 'right' : 'left'}" if dx != 0
    parts << "#{dy.abs} #{dy > 0 ? 'down' : 'up'}"    if dy != 0
    parts.empty? ? "here" : parts.join(", ")
  end

  # On maps that loop around, the short way may lead over the edge.
  def wrap(d, size, loops)
    return d unless loops && d.abs > size / 2
    d > 0 ? d - size : d + size
  end

  def dispose
    (@arrows + [@counter]).compact.each { |s| s.dispose }
    @counter.bitmap.dispose if @counter
    @bitmaps.values.each { |b| b.dispose }
  end
end

#==============================================================================
# ** Window_ChestSummary
#==============================================================================
class Window_ChestSummary < Window_Base
  def initialize
    super(0, 0, Graphics.width, fitting_height(1))
  end

  def set(zones, hiding)
    contents.clear
    total = zones.inject(0) { |s, z| s + z.total }
    left  = zones.inject(0) { |s, z| s + z.left + z.later }
    change_color(normal_color)
    draw_text(0, 0, contents_width, line_height,
              "Found #{total - left} / #{total}    Cleared #{zones.count { |z| z.left == 0 }} / #{zones.size}")
    change_color(system_color)
    draw_text(0, 0, contents_width, line_height, hiding ? "Shift: show cleared" : "Shift: hide cleared", 2)
    change_color(normal_color)
  end
end

#==============================================================================
# ** Window_ChestZones
#==============================================================================
class Window_ChestZones < Window_Selectable
  def initialize(y, height)
    @zones = []
    super(0, y, Graphics.width, height)
  end

  # With the Route Finder, the first row leads you to the nearest one.
  def zones=(list)
    @zones = ChestFinder.guides? ? [nil] + list : list
    self.oy = 0
    create_contents    # as tall as this list
    refresh
    select(@zones[0].nil? ? 0 : list.index { |z| z.here } || 0)
  end

  def item_max; @zones ? @zones.size : 0; end

  def draw_item(index)
    z = @zones[index]
    rect = item_rect_for_text(index)
    if z.nil?
      change_color(Color.new(255, 225, 130))
      draw_text(rect, "Nearest one I'm missing")
      change_color(normal_color)
      return
    end
    change_color(normal_color)
    draw_text(rect.x, rect.y, rect.width - 150, rect.height, z.here ? "#{z.name}  (you're here)" : z.name)
    if z.left == 0
      change_color(Color.new(140, 220, 150))
      draw_text(rect, "Cleared", 2)
    else
      draw_text(rect, "#{z.left} left of #{z.total}", 2)
    end
    change_color(normal_color)
  end

  def update_help
    z = @zones[index]
    if z.nil?
      return @help_window.set_text(ChestFinder.guides? ? "Enter: the Route Finder leads you to it.\nOn a zone: to the nearest one in that zone." : "Every zone is cleared.")
    end
    items = z.left - z.chests
    parts = []
    parts << "#{z.chests} chest#{'s' if z.chests != 1}"  if z.chests > 0
    parts << "#{items} pickup#{'s' if items != 1}" if items > 0
    line = parts.empty? ? "Nothing left here right now." : "Still here: #{parts.join(' and ')}."
    line += "\n#{z.later} more can appear as the story goes on." if z.later > 0
    @help_window.set_text(line)
  end

  # nil on the first row
  def zone; index >= 0 ? @zones[index] : nil; end
end

#==============================================================================
# ** Scene_ChestFinder
#==============================================================================
class Scene_ChestFinder < Scene_MenuBase
  def start
    super
    @summary_window = Window_ChestSummary.new
    @summary_window.viewport = @viewport
    @help_window = Window_Help.new
    @help_window.viewport = @viewport
    @help_window.y = Graphics.height - @help_window.height
    y = @summary_window.height
    @list_window = Window_ChestZones.new(y, @help_window.y - y)
    @list_window.viewport = @viewport
    @list_window.help_window = @help_window
    @list_window.set_handler(:ok,     method(:on_ok)) if ChestFinder.guides?
    @list_window.set_handler(:cancel, method(:return_scene))
    @zones  = ChestFinder.zones
    @hiding = false
    show
    @list_window.activate
  end

  def show
    @summary_window.set(@zones, @hiding)
    @list_window.zones = @hiding ? @zones.reject { |z| z.left == 0 } : @zones
  end

  # Starts the Route Finder. Once more on the one it's leading to: stops it.
  def on_ok
    z = @list_window.zone
    t = ChestFinder.nearest(z && ChestFinder::ZONES.find { |n, _| n == z.name }[1])
    if t && t == RouteFinder.guide
      RouteFinder.guide = nil
      @help_window.set_text("The Route Finder has stopped.")
    elsif t
      RouteFinder.guide = t
      return SceneManager.goto(Scene_Map)
    else
      Sound.play_buzzer
      @help_window.set_text(z && z.left == 0 ? "Nothing left there right now." : "There's no open way to one right now.")
    end
    @list_window.activate
  end

  def update
    super
    return unless Input.trigger?(:A) && !scene_changing?   # :A is Shift
    Sound.play_cursor
    @hiding = !@hiding
    show
  end
end

#==============================================================================
# ** Hooks
#==============================================================================
class << Input
  alias chestfinder_input_update update
  def update
    chestfinder_input_update
    ChestFinder.poll_key rescue nil
  end
end

class Scene_Map < Scene_Base
  alias chestfinder_update update
  def update
    chestfinder_update
    chestfinder_check_open
    return if scene_changing?
    @chest_marks ||= ChestMarks.new
    @chest_marks.update
  end

  alias chestfinder_terminate terminate
  def terminate
    chestfinder_terminate
    @chest_marks.dispose if @chest_marks
    @chest_marks = nil
  end

  def chestfinder_check_open
    return unless ChestFinder.requested?
    return if scene_changing?
    if $game_map.interpreter.running? || $game_message.busy?
      ChestFinder.clear_request   # not during cutscenes / events
      return
    end
    return if $game_player.moving?     # wait until the step finishes
    ChestFinder.clear_request
    Sound.play_ok
    SceneManager.call(Scene_ChestFinder)
  end
end
