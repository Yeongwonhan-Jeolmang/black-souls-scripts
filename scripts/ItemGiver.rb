#==============================================================================
# ** Item Giver                               BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Press F3 on the map to open a menu where you can give yourself items,
#    weapons and rings, sorted into categories, in any amount.
#
#  CONTROLS
#      Categories / list   arrows to move, Enter/Z to pick, Esc/X to go back
#      Amount              Left/Right ±1, Up/Down ±10, Q/W (page keys) min/max
#
#  STORY ITEMS (hidden unless you turn them on)
#    Things events check for, and that no shop sells: the fairy tales, the
#    Dungeon Key, the Invitation to Atlantica, the princesses' Favors and
#    so on. Having one early can skip or change story events, so they sit
#    in their own "Story" tab that only shows with ALLOW_STORY_ITEMS.
#
#  NEVER LISTED
#    - The game's key items. They aren't real items here: they're the menu
#      entries for the bonfire list, the smithy and the companion list, and
#      the game adds and removes them itself.
#    - Unused sample gear, companions' own weapons, blank entries.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Only opens on the map when no event,
#    cutscene or message is running. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module ItemGiver
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  OPEN_KEY          = 0x72  # key that opens the menu (Windows key code); 0x72 = F3
  ALLOW_STORY_ITEMS = false # show the Story tab. Risky: can skip or change story events

  # Extra IDs to hide
  BLOCK_ITEM_IDS   = []
  BLOCK_WEAPON_IDS = []
  BLOCK_ARMOR_IDS  = []

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # Settings come from the Mod Menu when it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  # Consumables that give souls or raise stats (the "Souls" tab).
  SOUL_IDS     = (9..16).to_a + (35..45).to_a + [187, 189]
  # Ore for reinforcing weapons.
  ORE_IDS      = [26, 27, 28, 29]
  # Items that teach a sorcery or miracle.
  SPELL_IDS    = (316..343).to_a + (400..403).to_a
  # Items that events check for and no shop sells:
  #   25 Tasty Milk          46 Desert Rose       50 Dungeon Key
  #   51 Anti-Fairy          52 Invitation to Atlantica
  #   53 Breadcrumb          55 Jeanne's Ashes    56 Kraken's Tentacle
  #   179 Alice's Ribbon     181 Black Ash        273-304 fairy tales
  STORY_ITEM_IDS = [25, 46, 50, 51, 52, 53, 55, 56, 179, 181] + (273..304).to_a
  # Rings given by the story:
  #   104 Ring of Iron Maiden   105-108, 113, 128 the Favors   131 Leaf's Ring
  STORY_RING_IDS = [104, 105, 106, 107, 108, 113, 128, 131]
  # 190 a costume that does nothing here; 272 a "====" divider.
  JUNK_ITEM_IDS  = [190, 272]

  # The game's own weapons start here; lower ones are unused sample gear
  # and companions' weapons.
  FIRST_WEAPON_ID = 101
  # Equip type of rings. All other armour is unused, or the outfit a
  # character always wears.
  RING_ETYPE = 4

  # Tabs: [label, symbol]
  CATEGORIES = [
    ["Items",     :items],
    ["Souls",     :souls],
    ["Ore",       :ore],
    ["Spells",    :spells],
    ["Weapons",   :weapons],
    ["Rings",     :rings],
    ["Story",     :story],
  ]

  #--------------------------------------------------------------------------
  # * Which tab something belongs in (nil = never listed)
  #--------------------------------------------------------------------------
  def self.category_of(obj)
    return nil unless obj && !obj.name.to_s.strip.empty?
    case obj
    when RPG::Item
      return nil if obj.itype_id != 1
      return nil if JUNK_ITEM_IDS.include?(obj.id) || BLOCK_ITEM_IDS.include?(obj.id)
      return :story  if STORY_ITEM_IDS.include?(obj.id)
      return :souls  if SOUL_IDS.include?(obj.id)
      return :ore    if ORE_IDS.include?(obj.id)
      return :spells if SPELL_IDS.include?(obj.id)
      :items
    when RPG::Weapon
      return nil if obj.id < FIRST_WEAPON_ID || BLOCK_WEAPON_IDS.include?(obj.id)
      :weapons
    when RPG::Armor
      return nil if obj.etype_id != RING_ETYPE || BLOCK_ARMOR_IDS.include?(obj.id)
      STORY_RING_IDS.include?(obj.id) ? :story : :rings
    end
  end

  # The tabs to show (the Story tab only when that setting is on).
  def self.categories
    CATEGORIES.reject { |_, sym| sym == :story && !opt(:ALLOW_STORY_ITEMS) }
  end

  # Everything is sorted in one pass the first time the menu opens, then
  # reused.
  def self.list(category)
    build_all unless @cache
    @cache[category] || []
  end

  def self.build_all
    @cache = {}
    CATEGORIES.each { |_, sym| @cache[sym] = [] }
    ($data_items + $data_weapons + $data_armors).each do |obj|
      sym = category_of(obj)
      @cache[sym] << obj if sym
    end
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

  def self.requested?;     @requested;         end
  def self.clear_request;  @requested = false; end
end

#==============================================================================
# ** Window_ItemGiverCategory - tab list on the left
#==============================================================================
class Window_ItemGiverCategory < Window_Command
  attr_reader :list_window

  def initialize(x, y, width, height)
    @win_width, @win_height = width, height
    super(x, y)
  end

  def window_width;  @win_width;  end
  def window_height; @win_height; end

  def make_command_list
    ItemGiver.categories.each { |label, sym| add_command(label, sym) }
  end

  def update
    super
    @list_window.category = current_symbol if @list_window
  end

  def list_window=(w)
    @list_window = w
    update
  end
end

#==============================================================================
# ** Window_ItemGiverList - items in the chosen tab
#==============================================================================
class Window_ItemGiverList < Window_Selectable
  #  Only the rows on screen are drawn (about 14), instead of a tall image
  #  holding the whole category. Switching tabs or scrolling just redraws
  #  the visible rows.
  def initialize(x, y, width, height)
    @data = []
    @vtop = 0
    super
    @category = :none
  end

  def category=(category)
    return if @category == category
    @category = category
    @data = ItemGiver.list(category)
    @vtop = 0
    redraw_visible
  end

  def col_max;  1;                     end
  def item_max; @data ? @data.size : 0; end
  def item;     @data && index >= 0 ? @data[index] : nil; end

  # Contents only as tall as the window's visible area
  def contents_height
    [height - standard_padding * 2, 1].max
  end

  # Scrolling: remember the top row ourselves instead of moving contents
  def top_row
    @vtop || 0
  end

  def top_row=(row)
    row = [[row, row_max - 1].min, 0].max
    return if row == @vtop
    @vtop = row
    redraw_visible
  end

  # Row positions are relative to the current top row
  def item_rect(index)
    rect = super
    rect.y -= top_row * item_height
    rect
  end

  def draw_all_items
    first = top_row
    last  = [first + page_row_max, item_max].min - 1
    (first..last).each { |i| draw_item(i) }
  end

  def redraw_visible
    contents.clear
    draw_all_items
  end

  def refresh
    @data = ItemGiver.list(@category)
    redraw_visible
  end

  def free_space(obj)
    $game_party.max_item_number(obj) - $game_party.item_number(obj)
  end

  def enable?(obj)
    obj && free_space(obj) > 0
  end

  def current_item_enabled?
    enable?(item)
  end

  def draw_item(index)
    obj = @data[index]
    return unless obj
    rect = item_rect(index)
    return if rect.y < 0 || rect.y >= contents.height
    rect.width -= 4
    draw_item_name(obj, rect.x, rect.y, enable?(obj), rect.width - 90)   # 24 icon, 66 "Own 99"
    change_color(normal_color, enable?(obj))
    draw_text(rect, sprintf("Own %2d", $game_party.item_number(obj)), 2)
  end

  def update_help
    @help_window.set_item(item)
  end
end

#==============================================================================
# ** Window_ItemGiverNumber - pick the amount
#==============================================================================
class Window_ItemGiverNumber < Window_Selectable
  attr_reader :number

  def initialize(x, y, width)
    super(x, y, width, fitting_height(3))
    @item, @max, @number = nil, 1, 1
    self.openness = 0
    deactivate
  end

  def setup(item, max)
    @item, @max, @number = item, max, 1
    refresh
  end

  def refresh
    contents.clear
    return unless @item
    draw_item_name(@item, 0, 0, true, contents_width - 100)
    change_color(normal_color)
    draw_text(0, 0, contents_width, line_height, sprintf("× %3d", @number), 2)
    change_color(system_color)
    draw_text(0, line_height, contents_width, line_height,
              "←→ ±1   ↑↓ ±10   Q/W min/max")
    draw_text(0, line_height * 2, contents_width, line_height,
              "Max: #{@max}     Enter: give   Esc: cancel")
    change_color(normal_color)
  end

  def update
    super
    return unless active && open?
    change_number(1)    if Input.repeat?(:RIGHT)
    change_number(-1)   if Input.repeat?(:LEFT)
    change_number(10)   if Input.repeat?(:UP)
    change_number(-10)  if Input.repeat?(:DOWN)
    change_number(100)  if Input.repeat?(:R)
    change_number(-100) if Input.repeat?(:L)
  end

  def change_number(amount)
    last = @number
    @number = [[@number + amount, 1].max, @max].min
    if @number != last
      Sound.play_cursor
      refresh
    end
  end
end

#==============================================================================
# ** Scene_ItemGiver
#==============================================================================
class Scene_ItemGiver < Scene_MenuBase
  CATEGORY_WIDTH = 130

  def start
    super
    ItemGiver.list(:items)   # sorts every category the first time
    create_help_window
    create_category_window
    create_list_window
    create_number_window
  end

  # Trim a height so a list shows whole rows only (no half-cut last row).
  def whole_rows(h)
    ((h - 24) / 24) * 24 + 24
  end

  def create_help_window
    @help_window = Window_Help.new
    @help_window.viewport = @viewport
    @help_window.set_text("Give yourself items. Pick a category.")
  end

  def create_category_window
    y = @help_window.height
    @category_window = Window_ItemGiverCategory.new(0, y, CATEGORY_WIDTH,
                                                    whole_rows(Graphics.height - y))
    @category_window.viewport = @viewport
    @category_window.set_handler(:ok,     method(:on_category_ok))
    @category_window.set_handler(:cancel, method(:return_scene))
  end

  def create_list_window
    y = @help_window.height
    @list_window = Window_ItemGiverList.new(CATEGORY_WIDTH, y,
                                            Graphics.width - CATEGORY_WIDTH,
                                            whole_rows(Graphics.height - y))
    @list_window.viewport = @viewport
    @list_window.help_window = @help_window
    @list_window.set_handler(:ok,     method(:on_item_ok))
    @list_window.set_handler(:cancel, method(:on_item_cancel))
    @category_window.list_window = @list_window
  end

  def create_number_window
    w = [Graphics.width - CATEGORY_WIDTH - 40, 420].min
    @number_window = Window_ItemGiverNumber.new(0, 0, w)
    @number_window.x = CATEGORY_WIDTH + (Graphics.width - CATEGORY_WIDTH - w) / 2
    @number_window.y = (Graphics.height - @number_window.height) / 2
    @number_window.viewport = @viewport
    @number_window.z = 200
    @number_window.set_handler(:ok,     method(:on_number_ok))
    @number_window.set_handler(:cancel, method(:on_number_cancel))
  end

  def on_category_ok
    if @list_window.item_max == 0
      Sound.play_buzzer
      @category_window.activate
      return
    end
    @list_window.activate
    @list_window.select(0)
  end

  def on_item_cancel
    @list_window.unselect
    @help_window.set_text("Give yourself items. Pick a category.")
    @category_window.activate
  end

  def on_item_ok
    item = @list_window.item
    @number_window.setup(item, @list_window.free_space(item))
    @number_window.open
    @number_window.activate
  end

  def on_number_ok
    item = @list_window.item
    $game_party.gain_item(item, @number_window.number)
    Sound.play_shop
    close_number
  end

  def on_number_cancel
    close_number
  end

  def close_number
    @number_window.close
    @number_window.deactivate
    @list_window.redraw_current_item
    @list_window.activate
  end
end

#==============================================================================
# ** Hooks
#==============================================================================
class << Input
  alias itemgiver_input_update update
  def update
    itemgiver_input_update
    ItemGiver.poll_key rescue nil
  end
end

class Scene_Map < Scene_Base
  alias itemgiver_update update
  def update
    itemgiver_update
    itemgiver_check_open
  end

  def itemgiver_check_open
    return unless ItemGiver.requested?
    return if scene_changing?
    if $game_map.interpreter.running? || $game_message.busy?
      ItemGiver.clear_request       # not during cutscenes / events
      return
    end
    return if $game_player.moving?  # wait until the step finishes
    ItemGiver.clear_request
    Sound.play_ok
    SceneManager.call(Scene_ItemGiver)
  end
end
