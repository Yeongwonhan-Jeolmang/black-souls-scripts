#==============================================================================
# ** Lost Souls Marker                      BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    After you die, a line at the bottom left says how many souls you left
#    behind and where. On that map a blue arrow points to them, until you've
#    picked them up.
#
#    With the Route Finder mod, its "Lost souls" page leads you back to them
#    exit by exit. With the World Map mod, they're marked there with a blue
#    dot.
#
#  GOOD TO KNOW
#    - The game lets you pick them up in most places, but a few
#      areas have no spot for them. The line then says "gone for good".
#    - Dying again still loses the ones you left before.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module LostSouls
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED    = true    # false = don't show anything
  SHOW_LINE  = true    # the line at the bottom left
  SHOW_ARROW = true    # the blue arrow
  AUTO_GUIDE = false   # true = the Route Finder starts leading you by itself

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  DROPPED  = 69                  # switch: souls are lying somewhere
  AMOUNT   = 19                  # variables
  PLACE    = [21, 22, 23]        # map, x, y
  PUT_DOWN = 33                  # the common event that puts them on the map
  NEVER    = [118]               # it knows this map, but the map has nowhere to put them

  ZONES = [
    ["Holy Forest", [10, 11, 13, 15]],
    ["Red Hood's House", [1, 3, 5]],
    ["Path to Lower Layer", [14]],
    ["Observed River", [85, 86]],
    ["Backyard", [89]],
    ["Behemoth Ranch", [35, 36, 37, 38, 50]],
    ["Graveyard Town Elixir", [67, 57]],
    ["Basement", [114, 53]],
    ["Forest of Abandoned", [18, 16, 19, 20]],
    ["Cathedral", [68]],
    ["Skeleton Maze Entrance", [69]],
    ["Great Wilhelm Bridge", [79]],
    ["Bremen House", [102]],
    ["Skeleton Maze", [70, 75, 113, 119, 142, 73]],
    ["The Secret Garden", [81, 80, 94]],
    ["Tainted Bog", [82]],
    ["Sea of Trash", [115, 116, 117]],
    ["Entrance into Darkness", [4]],
    ["Witch's House", [21, 22]],
    ["Abandoned Tent", [118]],
    ["Jacob's Disused Mine", [39, 40, 41, 42, 43, 108]],
    ["Underpass", [51, 47]],
    ["A dark place", [110]],
    ["Subterranean Land K'n-Yan", [8, 12, 17, 130, 132]],
    ["Warehouse", [23]],
    ["Helsa Desert", [49]],
    ["Empty Beach", [71, 74]],
    ["Sewers", [24, 25, 26]],
    ["Forest of Sabbath", [136, 137]],
    ["Underwater City Atlantica", [72]],
    ["Garden of Snow", [52]],
    ["Hotel Poseidon", [77, 84]],
    ["Inside Mermaid", [78, 76]],
    ["For My Dear Girl", [143]],
    ["Valley Checkpoint", [45, 103, 46]],
    ["Snow White Castle", [48, 54, 55]],
    ["Rotten Burg", [27, 131]],
    ["Gothel's Tower", [60, 62, 63, 64, 65]],
    ["Black Court", [133]],
    ["House of Truth", [28, 33, 111]],
    ["Fort Ivern", [30, 9, 6, 34]],
    ["Brothel 「Embryo's Dream」", [31]],
    ["Match Shop", [32]],
    ["Rabbit Hole", [56]],
    ["Bedroom", [144, 149, 150]],
    ["Old Rotten Burg", [134]],
    ["Wonderland", [83]],
    ["Succubus Church", [135]],
    ["Finished Tea Party", [107]],
    ["Riverside Bank", [138]],
    ["Dungeon", [2]],
    ["Alice's Library", [101]],
    ["The Lost Empire", [88, 95, 96, 91]],
    ["The Summit", [66]],
    ["Garden of Grief", [87]],
    ["Path of Dreams", [90]],
    ["Ash-Clad Stairway", [92]],
    ["Queen's Chamber", [93]],
  ]

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  # [map, x, y], or nil if there's nothing to get.
  def self.place
    return nil unless $game_switches[DROPPED] && amount > 0
    PLACE.map { |v| $game_variables[v] }
  end

  def self.amount; $game_variables[AMOUNT].to_i; end

  # Can they be picked up there? Only on the maps the game's event knows.
  def self.reachable?(map)
    e = $data_common_events[PUT_DOWN]
    @maps ||= e.list.select { |c| c.code == 111 && c.parameters[0, 2] == [1, PLACE[0]] }.map { |c| c.parameters[3] } - NEVER
    @maps.include?(map)
  end

  def self.zone(map)
    z = ZONES.find { |_, l| l.include?(map) }
    z ? z[0] : "another place"
  end

  def self.comma(n); n.to_s.reverse.scan(/\d{1,3}/).join(",").reverse; end

  def self.text
    map = place[0]
    where = map == $game_map.map_id ? "on this map" : "in #{zone(map)}"
    "#{comma(amount)} lost souls #{where}#{reachable?(map) ? '' : ", gone for good"}"
  end

  # Starts the Route Finder once for each time you die.
  def self.check_new
    now  = place
    seen = $game_system.instance_variable_get(:@lostsouls_seen)
    return if now == seen
    $game_system.instance_variable_set(:@lostsouls_seen, now)
    return unless now && opt(:AUTO_GUIDE) && guide? && reachable?(now[0])
    RouteFinder.guide = RouteFinder.souls
  end

  def self.guide?; defined?(RouteFinder) && RouteFinder.respond_to?(:souls); end

  # Is the Route Finder already leading there?
  def self.guided?
    guide? && RouteFinder.guide && RouteFinder.guide[0] == :souls
  end
end

#==============================================================================
# ** The arrow and the line on the map
#==============================================================================
class LostSoulsMarker
  Z    = 61
  BLUE = [120, 200, 255]

  def initialize
    @frame = 0
    @bitmaps = {}
  end

  def update
    @frame += 1
    LostSouls.check_new if @frame % 10 == 1
    place = LostSouls.opt(:ENABLED) ? LostSouls.place : nil
    place = nil if $game_map.interpreter.running? || $game_message.busy? || LostSouls.guided?
    here  = place && place[0] == $game_map.map_id && LostSouls.reachable?(place[0])
    draw_arrow(here && LostSouls.opt(:SHOW_ARROW) ? place[1, 2] : nil)
    draw_line(place && LostSouls.opt(:SHOW_LINE) ? LostSouls.text : "")
  end

  # The short way round on maps that wrap at the edges (the desert).
  def offset(spot)
    dx, dy = spot[0] - $game_player.x, spot[1] - $game_player.y
    w, h = $game_map.width, $game_map.height
    dx -= w * (dx <=> 0) if $game_map.loop_horizontal? && dx.abs * 2 > w
    dy -= h * (dy <=> 0) if $game_map.loop_vertical?   && dy.abs * 2 > h
    [dx, dy]
  end

  def draw_arrow(spot)
    unless spot
      @arrow.visible = false if @arrow
      return
    end
    dx, dy = offset(spot)
    unless @arrow
      @arrow = Sprite.new
      @arrow.z = Z
    end
    sx = ($game_map.adjust_x($game_player.x) + dx) * 32 + 16
    sy = ($game_map.adjust_y($game_player.y) + dy) * 32
    dir = :down
    if sx < 0 || sx > Graphics.width || sy < 8 || sy > Graphics.height - 8
      dx = sx - Graphics.width / 2
      dy = sy - Graphics.height / 2
      dir = dx.abs * Graphics.height > dy.abs * Graphics.width ? (dx > 0 ? :right : :left) : (dy > 0 ? :down : :up)
    end
    b = @arrow.bitmap = arrow(dir)
    bob = [0, 3, 6, 3][(@frame / 8) % 4]
    ax = [[sx - b.width / 2, 8].max, Graphics.width - b.width - 8].min
    ay = [[sy - b.height - 6, 8].max, Graphics.height - b.height - 8].min
    case dir
    when :right then ax -= bob
    when :left  then ax += bob
    when :up    then ay += bob
    else             ay -= [bob, ay].min
    end
    @arrow.x, @arrow.y = ax.to_i, ay.to_i
    @arrow.visible = true
  end

  # A 28-pixel triangle with a dark edge, one picture per direction.
  def arrow(dir)
    @bitmaps[dir] ||= begin
      side = [:left, :right].include?(dir)
      b = side ? Bitmap.new(16, 28) : Bitmap.new(28, 16)
      out = [:down, :right].include?(dir)
      14.times do |i|   # wide end first
        n = out ? i : 15 - i
        row(b, side, n, i, 28 - i * 2, Color.new(0, 0, 0, 230))
        row(b, side, out ? n + 1 : n - 1, i, 28 - i * 2, Color.new(0, 0, 0, 230))
      end
      10.times { |i| row(b, side, out ? i + 2 : 13 - i, i + 4, 20 - i * 2, Color.new(*BLUE)) }
      b
    end
  end

  def row(b, side, n, at, len, color)
    side ? b.fill_rect(n, at, 1, len, color) : b.fill_rect(at, n, len, 1, color)
  end

  # Above the Route Finder's line, if there is one.
  def draw_line(text)
    return if text.empty? && @line.nil?
    unless @line
      @line = Sprite.new
      @line.z = Z
      @line.bitmap = Bitmap.new(Graphics.width - 12, 26)
      @line.x = 6
      @line.y = Graphics.height - (defined?(RouteFinder) ? 60 : 32)
    end
    @line.visible = !text.empty?
    return if text == @drawn || text.empty?
    @drawn = text
    b = @line.bitmap
    b.clear
    b.font.size = 20
    w = [b.text_size(text).width + 18, b.width].min
    b.fill_rect(0, 0, w, 26, Color.new(0, 0, 0, 150))
    b.font.color = Color.new(190, 225, 255)
    b.draw_text(8, 0, w - 16, 26, text)
  end

  def dispose
    @bitmaps.values.each { |b| b.dispose }
    @arrow.dispose if @arrow
    return unless @line
    @line.bitmap.dispose
    @line.dispose
  end
end

class Scene_Map < Scene_Base
  alias lostsouls_update update
  def update
    lostsouls_update
    return if scene_changing?
    @lostsouls_marker ||= LostSoulsMarker.new
    @lostsouls_marker.update
  end

  alias lostsouls_terminate terminate
  def terminate
    lostsouls_terminate
    @lostsouls_marker.dispose if @lostsouls_marker
    @lostsouls_marker = nil
  end
end
