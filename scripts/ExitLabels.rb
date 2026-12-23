#==============================================================================
# ** Exit Labels                              BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    When you get close to a door, path or map edge, a small label shows
#    where it leads: "To Rotten Burg". If it stays in the same zone it says
#    "Another part of Holy Forest".
#
#  GOOD TO KNOW
#    It names the place even if you've never been there.
#
#    It reads where the exit goes at that moment, so an exit that leads
#    somewhere else later in the story gets the right name then. Doors that
#    are still locked have no label until they open.
#
#    Warps you choose from a menu, and places without a name in the game,
#    have no label. Labels hide during conversations and cutscenes.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module ExitLabels
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED   = true   # show the labels
  SAME_ZONE = true   # also label exits that stay in the same zone
  RANGE     = 5      # how close you have to be, in steps

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # The game's own name for each place, and the maps that use it.
  PLACES = {
    "Red Hood's House" => [1, 3, 5],
    "Dungeon" => [2, 98],
    "Entrance into Darkness" => [4],
    "Fort Ivern" => [6, 9, 30, 34, 99, 100],
    "Subterranean Land K'n-Yan" => [8, 12, 17, 130, 132],
    "Holy Forest" => [10, 11, 13, 15, 127, 128, 129, 146],
    "Path to Lower Layer" => [14, 147],
    "Forest of Abandoned" => [16, 18, 19, 20],
    "Witch's House" => [21, 22],
    "Warehouse" => [23],
    "Sewers" => [24, 25, 26],
    "Rotten Burg" => [27, 131],
    "House of Truth" => [28, 33, 111],
    "Brothel 「Embryo's Dream」" => [31],
    "Match Shop" => [32],
    "Behemoth Ranch" => [35, 36, 37, 38, 50],
    "Jacob's Disused Mine" => [39, 40, 41, 42, 43, 108],
    "Valley Checkpoint" => [45, 46, 103],
    "Underpass" => [47, 51],
    "Snow White Castle" => [48, 54, 55],
    "Helsa Desert" => [49],
    "Garden of Snow" => [52],
    "Basement" => [53, 114],
    "Rabbit Hole" => [56],
    "Graveyard Town Elixir" => [57, 67],
    "Gothel's Tower" => [60, 62, 63, 64, 65],
    "The Summit" => [66],
    "Cathedral" => [68],
    "Skeleton Maze Entrance" => [69],
    "Skeleton Maze" => [70, 73, 75, 113, 119, 142],
    "Empty Beach" => [71, 74],
    "Underwater City Atlantica" => [72],
    "Inside Mermaid" => [76, 78],
    "Hotel Poseidon" => [77, 84],
    "Great Wilhelm Bridge" => [79],
    "The Secret Garden" => [80, 81, 94],
    "Tainted Bog" => [82],
    "Wonderland" => [83],
    "Observed River" => [85, 86],
    "Garden of Grief" => [87],
    "The Lost Empire" => [88, 91, 95, 96],
    "Backyard" => [89],
    "Path of Dreams" => [90],
    "Ash-Clad Stairway" => [92],
    "Queen's Chamber" => [93],
    "Alice's Library" => [101],
    "Bremen House" => [102],
    "Gathering of Black Souls" => [105, 109],
    "End of the Journey" => [106],
    "Finished Tea Party" => [107],
    "Sea of Trash" => [115, 116, 117],
    "Abandoned Tent" => [118],
    "Black Court" => [133],
    "Old Rotten Burg" => [134],
    "Succubus Church" => [135],
    "Forest of Sabbath" => [136, 137],
    "Riverside Bank" => [138],
    "Trial Battle" => [139, 140],
    "Her Room" => [141],
    "For My Dear Girl" => [143],
    "Bedroom" => [144, 149, 150],
  }
  NAMES = {}
  PLACES.each { |name, maps| maps.each { |m| NAMES[m] = name } }

  # Settings come from the Mod Menu when it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  # The map a transfer event leads to when you walk into it, or nil if it
  # isn't a plain exit: it asks something first, starts a fight, or can
  # lead to more than one place.
  def self.destination(list)
    return nil unless list
    return nil if list.any? { |c| c.code == 102 || c.code == 301 }
    moves = list.select { |c| c.code == 201 }
    return nil if moves.empty? || moves.any? { |c| c.parameters[0] != 0 }
    maps = moves.map { |c| c.parameters[1] }.uniq
    maps.size == 1 && maps[0] != $game_map.map_id ? maps[0] : nil
  end

  # Text for an exit from this map to that one, or nil for no label.
  def self.text(from, to)
    name = NAMES[to]
    return nil unless name
    return "To #{name}" if name != NAMES[from]
    opt(:SAME_ZONE) ? "Another part of #{name}" : nil
  end

  # Exits on this map, tiles side by side with the same text joined up:
  # [text, [[x, y], ...]]
  def self.exits
    tiles = {}
    $game_map.events.values.each do |ev|
      next unless ev.trigger == 1
      to = destination(ev.list)
      t  = to && text($game_map.map_id, to)
      (tiles[t] ||= []) << [ev.x, ev.y] if t
    end
    groups = []
    tiles.each do |t, list|
      until list.empty?
        group = [list.shift]
        group.each do |x, y|   # grows while it runs
          near, list = list.partition { |a, b| (a - x).abs <= 1 && (b - y).abs <= 1 }
          group.concat(near)
        end
        groups << [t, group]
      end
    end
    groups
  end
end

#==============================================================================
# ** ExitLabelSprites - the labels on the map
#==============================================================================
class ExitLabelSprites
  Z       = 61
  HEIGHT  = 26
  RECHECK = 30    # frames between looks at the exits
  FADE    = 24    # opacity change per frame

  def initialize
    @sprites = {}   # group => sprite
    @groups  = []
    @frame   = 0
  end

  def update
    @frame += 1
    if @map_id != $game_map.map_id
      clear
      @map_id = $game_map.map_id
      @groups = ExitLabels.exits
    elsif @frame % RECHECK == 0
      @groups = ExitLabels.exits
    end
    show = ExitLabels.opt(:ENABLED) && !$game_map.interpreter.running? && !$game_message.busy?
    near = show ? @groups.select { |g| near_tiles(g).size > 0 } : []
    near.each { |g| @sprites[g] ||= new_label(g[0]) }
    taken = []
    @sprites.keys.each do |g|
      s = @sprites[g]
      if near.include?(g)
        place(s, g, taken)
        s.opacity = [s.opacity + FADE, 255].min
      else
        s.opacity -= FADE
        remove(g) if s.opacity <= 0 || !show
      end
    end
  end

  def near_tiles(group)
    r = ExitLabels::RANGE
    group[1].select { |x, y| ($game_player.x - x).abs <= r && ($game_player.y - y).abs <= r }
  end

  # Above the middle of the tiles near you, inside the screen, and not on
  # top of another label.
  def place(sprite, group, taken)
    tiles = near_tiles(group)
    x = tiles.inject(0.0) { |s, t| s + $game_map.adjust_x(t[0]) } / tiles.size * 32 + 16
    y = tiles.map { |t| $game_map.adjust_y(t[1]) }.min * 32 - HEIGHT - 4
    w = sprite.bitmap.width
    x = [[x.to_i - w / 2, 4].max, Graphics.width - w - 4].min
    y = [[y.to_i, 36].max, Graphics.height - HEIGHT - 4].min
    y += HEIGHT + 2 while taken.any? { |a, b, c| (b - y).abs < HEIGHT && a < x + w && x < a + c }
    y = 36 if y > Graphics.height - HEIGHT
    taken << [x, y, w]
    sprite.x, sprite.y = x, y
  end

  def new_label(text)
    s = Sprite.new
    s.bitmap = Bitmap.new(1, 1)
    s.bitmap.font.size = 20
    w = s.bitmap.text_size(text).width + 20
    s.bitmap.dispose
    b = s.bitmap = Bitmap.new(w, HEIGHT)
    b.fill_rect(0, 0, w, HEIGHT, Color.new(0, 0, 0, 160))
    b.font.size  = 20
    b.font.color = Color.new(255, 240, 200)
    b.draw_text(8, 0, w - 16, HEIGHT, text, 1)
    s.z = Z
    s.opacity = 0
    s
  end

  def remove(group)
    s = @sprites.delete(group)
    s.bitmap.dispose
    s.dispose
  end

  def clear
    @sprites.keys.each { |g| remove(g) }
  end
end

#==============================================================================
# ** Hooks
#==============================================================================
class Scene_Map < Scene_Base
  alias exitlabels_update update
  def update
    exitlabels_update
    return if scene_changing?
    @exit_labels ||= ExitLabelSprites.new
    @exit_labels.update
  end

  alias exitlabels_terminate terminate
  def terminate
    exitlabels_terminate
    @exit_labels.clear if @exit_labels
    @exit_labels = nil
  end
end
