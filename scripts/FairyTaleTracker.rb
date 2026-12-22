#==============================================================================
# ** Fairy Tale Tracker                       BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Press Shift+F4 on the map for a checklist of all 32 fairy tales: which
#    ones you have, which are already on the library shelves, and which are
#    missing.
#
#  SPOILERS
#    Where to find the missing ones is hidden at first. Press Enter in the
#    list to show or hide it.
#
#  GOOD TO KNOW
#    Eight of them belong to companions, and most of those only turn up
#    when that companion is lost. They go on their own shelves, and aren't
#    part of the 24 that Alice's Library asks for.
#
#    It only reads your progress. It never changes anything.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module FairyTaleTracker
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  OPEN_KEY   = 0x73   # used with Shift (Windows key code); 0x73 = F4 (plain F4 is Stealth Mode)
  SHOW_WHERE = false  # true = show where to find missing ones from the start (spoilers)

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # item, name, its shelf [map, event], where to find it (two lines)
  Tale = Struct.new(:item, :name, :shelf, :where)
  TALES = [
    Tale.new(273, "Hansel & Gretel",         [101, 8],  "Witch's House, at the end of Hansel and Gretel's\nstory."),
    Tale.new(274, "Three Little Pigs",       [101, 10], "On the ground in the last area of the Behemoth\nRanch."),
    Tale.new(275, "King's New Clothes",      [101, 11], "Beat the Iron King in the House of Truth, Rotten\nBurg."),
    Tale.new(276, "Knight in Armor",         [101, 12], "Beat the Knight in Armor in Fort Ivern."),
    Tale.new(277, "Dog of Elixir",           [101, 13], "Beat Patrasche in the Cathedral, Graveyard Town\nElixir."),
    Tale.new(278, "Singing Bone",            [101, 14], "Beat the Singing Bone, in a dark place reached\nfrom the second area of the Skeleton Maze."),
    Tale.new(279, "Pied Piper of Elixir",    [101, 15], "Beat the Pied Piper in the Sewers."),
    Tale.new(280, "Musicians of Bremen",     [101, 16], "Beat the band in Bremen House, Behemoth Ranch."),
    Tale.new(281, "Ugly Duckling",           [101, 17], "Beat the Ugly Duckling in the Dungeon of Fort\nIvern."),
    Tale.new(282, "Jack and Beanstalk",      [101, 18], "Beat Jack in the first area of the Forest of\nAbandoned. He appears after one major boss."),
    Tale.new(283, "Peter Pan",               [101, 19], "Beat Peter Pan in Gothel's Tower."),
    Tale.new(284, "Adventures of Sinbad",    [101, 20], "Beat Sinbad at Hotel Poseidon. He appears after\nthree princesses."),
    Tale.new(285, "Alladin and Wonderful Lamp", [101, 21], "Beat Aladdin in the Helsa Desert."),
    Tale.new(286, "King with Donkey Ears",   [101, 22], "Beat the Donkey King in Snow White Castle. He\nappears once Snow White is beaten."),
    Tale.new(287, "Iron Hans",               [101, 23], "Beat Iron Hans in the second area of the Skeleton\nMaze."),
    Tale.new(288, "Beauty and Beast",        [101, 24], "Beat La Belle in the Lost Empire. If you let her\ngo, look around the first area again."),
    Tale.new(289, "Tortoise and Hare",       [101, 25], "Secret Garden: open the treasure chest, then look\nwhere the two knights were."),
    Tale.new(296, "Pinocchio",               [101, 26], "Beat Pinocchio in Hotel Poseidon."),
    Tale.new(297, "Rapunzel",                [101, 29], "Beat Rapunzel at the Summit of Gothel's Tower."),
    Tale.new(298, "Princess Frog",           [101, 31], "Beat Princess Frog in the Tainted Bog."),
    Tale.new(299, "Little Mermaid",          [101, 32], "Beat the Little Mermaid in Atlantica."),
    Tale.new(300, "Snow White",              [101, 30], "Beat Snow White in the Basement of her castle."),
    Tale.new(301, "Cinderella",              [101, 28], "Beat Cinderella in the Queen's Chamber, the Lost\nEmpire."),
    Tale.new(303, "North Wind and Sun",      [101, 27], "Beat the Knight of the Sun in the Queen's Chamber,\nthe Lost Empire."),
    Tale.new(291, "Alice in Wonderland",     [104, 7],  "Alice's Library, after 24 fairy tales are on the\nshelves. Costs Alice."),
    Tale.new(290, "Little Match Girl",       [104, 6],  "Only if Elma is lost."),
    Tale.new(292, "Wizard of Oz",            [104, 8],  "Only if Dorothy is lost."),
    Tale.new(293, "Jeanne d'Arc",            [104, 2],  "Only if Jeanne is lost, or if Keto is killed\nbefore he revives her."),
    Tale.new(294, "Golden Goose",            [104, 4],  "Only if Goose is lost."),
    Tale.new(295, "Saint of Alexandria",     [104, 5],  "Only if Catherine is lost."),
    Tale.new(302, "Queen Elisabeth",         [104, 9],  "Only if Elisabeth is lost."),
    Tale.new(304, "Little Red Riding Hood",  [104, 10], "Only if Red Hood is lost."),
  ]

  # Settings come from the Mod Menu when it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  # Without the Mod Menu the choice lasts until the game is closed.
  def self.show_where?
    return opt(:SHOW_WHERE) if defined?(ModSettings)
    @show_where.nil? ? SHOW_WHERE : @show_where
  end

  def self.toggle_where
    on = !show_where?
    defined?(ModSettings) ? ModSettings.set_opt(self, :SHOW_WHERE, on) : @show_where = on
  end

  # :bag, :shelf or :missing. A filled shelf has its self switch A on.
  def self.state(tale)
    return :shelf if $game_self_switches[[tale.shelf[0], tale.shelf[1], "A"]]
    $game_party.item_number($data_items[tale.item]) > 0 ? :bag : :missing
  end

  def self.found; TALES.count { |t| state(t) != :missing }; end
  def self.placed; TALES.count { |t| state(t) == :shelf }; end

  #--------------------------------------------------------------------------
  # * Hotkey (only while the game window is focused)
  #--------------------------------------------------------------------------
  GetAsyncKeyState    = Win32API.new('user32', 'GetAsyncKeyState', 'i', 'i')
  GetForegroundWindow = Win32API.new('user32', 'GetForegroundWindow', '', 'i')
  GAME_HWND = Win32API.new('user32', 'FindWindowA', 'pp', 'i').call('RGSS Player', 0)

  def self.poll_key
    down = (GetAsyncKeyState.call(OPEN_KEY) & 0x8000) != 0
    down &&= (GetAsyncKeyState.call(0x10) & 0x8000) != 0   # with Shift
    down &&= (GetAsyncKeyState.call(0x12) & 0x8000) == 0   # Alt+F4 closes the game
    down &&= (GAME_HWND == 0 || GetForegroundWindow.call == GAME_HWND)
    @requested = true if down && !@was_down && SceneManager.scene.is_a?(Scene_Map)   # only on the map, so a press elsewhere isn't saved up for later
    @was_down = down
  end

  def self.requested?;    @requested;         end
  def self.clear_request; @requested = false; end
end

#==============================================================================
# ** Window_FairySummary
#==============================================================================
class Window_FairySummary < Window_Base
  def initialize
    super(0, 0, Graphics.width, fitting_height(1))
    refresh
  end

  def refresh
    contents.clear
    change_color(normal_color)
    draw_text(0, 0, contents_width, line_height,
              "Found #{FairyTaleTracker.found} / #{FairyTaleTracker::TALES.size}    On shelves #{FairyTaleTracker.placed}")
    change_color(system_color)
    draw_text(0, 0, contents_width, line_height,
              FairyTaleTracker.show_where? ? "Enter: hide places" : "Enter: show places", 2)
    change_color(normal_color)
  end
end

#==============================================================================
# ** Window_FairyList
#==============================================================================
class Window_FairyList < Window_Selectable
  def initialize(y, height)
    super(0, y, Graphics.width, height)
    refresh
    select(0)
  end

  def item_max; FairyTaleTracker::TALES.size; end
  def tale;     FairyTaleTracker::TALES[index]; end

  LABELS = { :bag => "In your bag", :shelf => "On the shelf", :missing => "Missing" }

  def draw_item(index)
    t = FairyTaleTracker::TALES[index]
    state = FairyTaleTracker.state(t)
    rect = item_rect_for_text(index)
    change_color(normal_color, state != :missing)
    draw_text(rect.x, rect.y, rect.width - 140, rect.height, t.name)
    change_color(Color.new(140, 220, 150)) if state != :missing
    draw_text(rect, LABELS[state], 2)
    change_color(normal_color)
  end

  def update_help
    return unless tale
    @help_window.set_text(
      if FairyTaleTracker.state(tale) != :missing then "You have this one."
      elsif FairyTaleTracker.show_where?          then tale.where
      else "Still missing.\nPress Enter to show where to find them (spoilers)."
      end)
  end
end

#==============================================================================
# ** Scene_FairyTaleTracker
#==============================================================================
class Scene_FairyTaleTracker < Scene_MenuBase
  def start
    super
    @summary_window = Window_FairySummary.new
    @summary_window.viewport = @viewport
    @help_window = Window_Help.new
    @help_window.viewport = @viewport
    @help_window.y = Graphics.height - @help_window.height
    y = @summary_window.height
    @list_window = Window_FairyList.new(y, @help_window.y - y)
    @list_window.viewport = @viewport
    @list_window.help_window = @help_window
    @list_window.set_handler(:ok,     method(:on_toggle))
    @list_window.set_handler(:cancel, method(:return_scene))
    @list_window.activate
  end

  def on_toggle
    FairyTaleTracker.toggle_where
    @summary_window.refresh
    @list_window.update_help
    @list_window.activate
  end
end

#==============================================================================
# ** Hooks
#==============================================================================
class << Input
  alias fairytracker_input_update update
  def update
    fairytracker_input_update
    FairyTaleTracker.poll_key rescue nil
  end
end

class Scene_Map < Scene_Base
  alias fairytracker_update update
  def update
    fairytracker_update
    fairytracker_check_open
  end

  def fairytracker_check_open
    return unless FairyTaleTracker.requested?
    return if scene_changing?
    if $game_map.interpreter.running? || $game_message.busy?
      FairyTaleTracker.clear_request   # not during cutscenes / events
      return
    end
    return if $game_player.moving?     # wait until the step finishes
    FairyTaleTracker.clear_request
    Sound.play_ok
    SceneManager.call(Scene_FairyTaleTracker)
  end
end
