#==============================================================================
# ** Shop Anywhere                            BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Press B on the map for a list of the sellers you've met. Pick one to
#    open their shop from wherever you are, with their own goods and prices.
#
#  GOOD TO KNOW
#    - A seller is listed once their shop is open to you: most of them after
#      the first talk, others after you've opened the shop once.
#    - The Prayer Master's goods grow with the story, as they do with him.
#    - Sellers who have died or left are greyed out. Set GONE_TOO to true to
#      keep buying from the ones whose shop you opened with this installed.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module ShopAnywhere
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  OPEN_KEY = 0x42    # B
  GONE_TOO = false   # true = sellers who died or left still sell

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # name, where, the events that sell: [map, event]
  Seller = Struct.new(:name, :where, :spots)
  SELLERS = [
    Seller.new("Prayer Master",   "Holy Forest: items",        [[10, 2]]),
    Seller.new("Nameless Trader", "Holy Forest: items",        [[11, 18]]),
    Seller.new("Elisabeth",       "Holy Forest: souls",        [[10, 26]]),
    Seller.new("Dorothy",         "Witch's House: sorcery",    [[10, 28], [22, 8]]),
    Seller.new("Elma",            "Match Shop: matches",       [[11, 16], [32, 3]]),
    Seller.new("Catherine",       "Cathedral: miracles",       [[10, 21], [68, 66]]),
    Seller.new("Keto",            "Skeleton Maze: sorcery",    [[119, 7]]),
    Seller.new("Hein",            "Graveyard Town: souls",     [[57, 20], [133, 16]]),
    Seller.new("Sinful Donell",   "Tainted Bog: sins",         [[82, 66]]),
  ]
  MASTER_SHOP = 14   # the Prayer Master's shop, a common event that goes by...
  STORY       = 11   # ...the major bosses beaten

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  #--------------------------------------------------------------------------
  # * Goods: [list for the shop, can you only buy?], read from the game
  #--------------------------------------------------------------------------
  # Those of the first shop in a list of commands.
  def self.goods_in(list, from = 0)
    at = (from...list.size).find { |i| list[i].code == 302 }
    if at.nil?
      return master_goods if list.any? { |c| c.code == 117 && c.parameters[0] == MASTER_SHOP }
      return nil
    end
    goods = [list[at].parameters]
    goods << list[at].parameters while (at += 1) < list.size && list[at].code == 605
    [goods, goods[0][4]]
  end

  # The Prayer Master: "if so many bosses are beaten", then a shop.
  def self.master_goods
    list = $data_common_events[MASTER_SHOP].list
    beaten = $game_variables[STORY]
    at = list.index do |c|
      p = c.parameters
      c.code == 111 && p[0] == 1 && p[1] == STORY && (p[4] == 0 ? beaten == p[3] : beaten >= p[3])
    end
    at && goods_in(list, at)
  end

  # The page an event shows now, worked out by the game (and other mods).
  def self.page(map, id)
    data = load_data(sprintf("Data/Map%03d.rvdata2", map)).events[id]
    ev = Game_Event.allocate
    ev.instance_variable_set(:@map_id, map)
    ev.instance_variable_set(:@event, data)
    [ev.find_proper_page, data.pages]
  end

  # Their goods now, or nil if they don't sell to you (yet, or anymore).
  # Someone whose very first page sells counts once you've been there.
  def self.goods(seller)
    any = nil
    seller.spots.each do |map, id|
      now, pages = page(map, id)
      sold = now && goods_in(now.list)
      return sold if sold && (!now.equal?(pages[0]) || starts_with_condition?(now) || visited?(seller))
      any ||= pages.reverse.map { |pg| goods_in(pg.list) }.compact.first
    end
    any if opt(:GONE_TOO) && visited?(seller)
  end

  def self.starts_with_condition?(page)
    c = page.condition
    c.switch1_valid || c.variable_valid || c.self_switch_valid
  end

  # [[seller, goods or nil]...], without those you haven't met
  def self.open_shops
    SELLERS.map { |s| [s, goods(s)] }.select { |s, g| g || visited?(s) }
  end

  #--------------------------------------------------------------------------
  # * Shops you've been in, kept in your save
  #--------------------------------------------------------------------------
  def self.log
    $game_system.instance_variable_get(:@shopanywhere) || $game_system.instance_variable_set(:@shopanywhere, {})
  end

  def self.visited?(seller); log[seller.name]; end

  def self.visit(list, map, event)
    s = if list.equal?($data_common_events[MASTER_SHOP].list) then SELLERS[0]
        else SELLERS.find { |x| x.spots.include?([map, event]) }
        end
    log[s.name] = true if s
  end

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

class Game_Interpreter
  #--------------------------------------------------------------------------
  # * Shop Processing: remember where you've been
  #--------------------------------------------------------------------------
  alias shopanywhere_command_302 command_302
  def command_302
    ShopAnywhere.visit(@list, @map_id, @event_id) rescue nil
    shopanywhere_command_302
  end
end

#==============================================================================
# ** Screen
#==============================================================================
class Window_ShopList < Window_Selectable
  def initialize(shops)
    @shops = shops
    super(60, 0, 520, fitting_height([[shops.size, 1].max, 12].min))
    self.y = (Graphics.height - height) / 2
    refresh
    activate
    select(0) unless shops.empty?
  end

  def item_max; @shops ? @shops.size : 0; end
  def shop;     @shops[index];            end

  def draw_item(i)
    seller, goods = @shops[i]
    rect = item_rect_for_text(i)
    change_color(normal_color, !goods.nil?)
    draw_text(rect.x, rect.y, 190, line_height, seller.name)
    draw_text(rect.x + 196, rect.y, rect.width - 196, line_height, goods ? seller.where : "No longer there", 2)
  end

  def refresh
    super
    return unless @shops.empty?
    change_color(normal_color, false)
    draw_text(4, 0, contents.width - 8, line_height, "You haven't met anyone who sells things yet.")
  end

  def current_item_enabled?; index >= 0 && !shop[1].nil?; end
  def ok_enabled?;           true;                         end

  def process_ok
    current_item_enabled? ? super : Sound.play_buzzer
  end
end

class Scene_ShopAnywhere < Scene_MenuBase
  LAST = []   # the row you were on, for coming back from a shop

  def start
    super
    @list_window = Window_ShopList.new(ShopAnywhere.open_shops)
    @list_window.select(LAST[0]) if LAST[0] && LAST[0] < @list_window.item_max
    LAST.clear
    @list_window.set_handler(:ok,     method(:on_ok))
    @list_window.set_handler(:cancel, method(:return_scene))
  end

  def on_ok
    LAST[0] = @list_window.index
    goods, only_buy = @list_window.shop[1]
    SceneManager.call(Scene_Shop)
    SceneManager.scene.prepare(goods, only_buy)
  end

  def update
    super
    ShopAnywhere.clear_request
  end
end

#==============================================================================
# ** Hotkey
#==============================================================================
class << Input
  alias shopanywhere_update update
  def update
    shopanywhere_update
    ShopAnywhere.poll_key rescue nil
  end
end

class Scene_Map < Scene_Base
  alias shopanywhere_update update
  def update
    shopanywhere_update
    shopanywhere_check_open
  end

  def shopanywhere_check_open
    return unless ShopAnywhere.requested?
    if scene_changing? || $game_map.interpreter.running? || $game_message.visible
      ShopAnywhere.clear_request
      return
    end
    return if $game_player.moving?
    ShopAnywhere.clear_request
    Sound.play_ok
    Scene_ShopAnywhere::LAST.clear
    SceneManager.call(Scene_ShopAnywhere)
  end
end
