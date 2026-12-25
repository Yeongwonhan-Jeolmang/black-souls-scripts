#==============================================================================
# ** Boss Tracker                             BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Press Shift+F8 on the map for a checklist of every boss: which ones
#    you've beaten, where to find the others, their HP, what they're weak
#    to, what they resist and what they always drop.
#
#    There are four pages:
#      Story         the major bosses and the five princesses
#      Optional      everyone else
#      Companions    companions you only have to fight if you lose them
#      Final routes  bosses of endings C and D
#
#  GOOD TO KNOW
#    HP and weaknesses are read from the game, so HP already includes your
#    difficulty stage.
#
#    It reads the game's own records, so bosses you beat before installing
#    it are already ticked. It never changes anything.
#
#  SPOILERS
#    It names every boss, including ones you haven't met.
#
#  CONTROLS
#    Left/Right page    Up/Down pick a boss    Shift hide/show beaten
#    Esc close
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module BossTracker
  #============================================================================
  # SETTINGS
  #============================================================================

  OPEN_KEY  = 0x77   # used with Shift (Windows key code); 0x77 = F8 (plain F8 is One-Hit Kill)

  DONE_MARK = "●"    # beaten
  TODO_MARK = "○"    # not beaten yet

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # name, where, records, enemies you start against, enemies it turns into
  # with full HP again, its other forms (HP carries on)
  #   records  [:sw, switch] or [:ss, map, event, "A".."D"]: any one of them
  #            on means beaten; [:all, a, b] needs both switches on.
  #   enemies  [id, id, ...] or [[id, "short name"], ...]
  Boss = Struct.new(:name, :where, :records, :enemies, :refills, :forms)

  def self.b(name, where, records, enemies, refills = [], forms = [])
    Boss.new(name, where, records, enemies, refills, forms)
  end

  PAGES = [
    ["Story", :story], ["Optional", :optional], ["Companions", :companions], ["Final routes", :final],
  ]

  BOSSES = {
    :story => [
      b("Hansel & Gretel", "Witch's House, or the forest late in their story", [[:sw, 17], [:sw, 549], [:sw, 550]], nil),
      b("Iron King", "House of Truth, Rotten Burg", [[:sw, 42]], [119], [], [120]),
      b("Knight in Armor", "Fort Ivern", [[:sw, 46]], [[123, "Knight"], [124, "Bowman"]]),
      b("Hyena of Hunger", "Behemoth Ranch, the last area", [[:sw, 47]], [121]),
      b("Behemoth", "Jacob's Disused Mine; the Summit if it beat you there", [[:sw, 50]], nil),
      b("Patrasche", "Cathedral, Graveyard Town Elixir", [[:sw, 52]], [125]),
      b("Singing Bone", "A dark place off the Skeleton Maze's second area", [[:sw, 53]], [126]),
      b("Beast Adam & La Belle", "The Lost Empire", [[:sw, 426], [:sw, 427], [:sw, 428], [:sw, 429]], [[159, "Adam"], [160, "La Belle"]]),
      b("Trashlord Kraken", "Sea of Trash", [[:sw, 97]], [[206, "Trashlord"], [205, "Kraken"]]),
      b("Nameless Demon", "Forest of Sabbath", [[:sw, 494]], [238]),
      b("Divine Mistake Lilith", "Succubus Church, Old Rotten Burg", [[:sw, 385]], [239]),
      b("Princess Rapunzel", "The Summit of Gothel's Tower", [[:sw, 178]], [135], [], [134]),
      b("Princess Frog", "Tainted Bog, past the Great Wilhelm Bridge", [[:sw, 179]], [[131, "Frog"], [132, "Sage"], [133, "Soldier"]], [], [211]),
      b("Princess Snow White", "Basement of Snow White Castle", [[:sw, 176]], [138], [213]),
      b("Princess Little Mermaid", "Inside Mermaid, Atlantica (needs the Invitation)", [[:sw, 177]], [136], [], [137]),
      b("Princess Cinderella", "Queen's Chamber, after the other four princesses", [[:sw, 180]], [218], [141]),
    ],
    :optional => [
      b("Ugly Duckling", "The Dungeon of Fort Ivern", [[:ss, 2, 13, "D"]], [152]),
      b("Drake Helkaiser", "Fort Ivern", [[:sw, 15]], [115]),
      b("Rotting Drake Helkaiser", "Great Wilhelm Bridge", [[:sw, 68]], [129]),
      b("Undead Drake Helkaiser", "Tainted Bog, after the fight on the bridge", [[:sw, 81]], [130]),
      b("Beanstalk Jack", "Forest of Abandoned, after 1 major boss", [[:ss, 18, 32, "D"]], [153]),
      b("Pied Piper of Elixir", "Sewers", [[:sw, 73]], [144]),
      b("Bremen Band", "Bremen House, off the Behemoth Ranch", [[:sw, 49]], [[148, "Donkey"], [149, "Dog"], [150, "Cat"], [151, "Chicken"]]),
      b("Wilt", "Witch's House, late in Hansel and Gretel's story", [[:sw, 389]], [[236, "as himself"], [240, "as a beast"]]),
      b("Vampire", "The Brothel in Rotten Burg, after the Knight in Armor", [[:sw, 555]], [249]),
      b("One Who Observes", "Observed River", [[:sw, 54]], [142], [], [143]),
      b("Black Vanguard Lindamea", "Hunts you in many areas once you have 5 Sins", [[:sw, 63]], [187]),
      b("Black Condemner Miranda", "Hunts you in the Tainted Bog at 5 Sins", [[:sw, 217], [:sw, 216], [:sw, 219]], [189]),
      b("Black Arbiter Hein", "A house in Graveyard Town Elixir", [[:sw, 65]], [188]),
      b("Black Chaplain Ezwald", "Holy Forest, after 2 major bosses (removes Sins)", [[:sw, 167]], [190]),
      b("Black Judge Baphomet", "Black Court. Beating her closes ending D", [[:sw, 557]], [230], [231]),
      b("Prayer Master", "Holy Forest. Beating him ends levelling up for good", [[:sw, 172]], [176]),
      b("Peter Pan", "Gothel's Tower, after pulling a lever higher up", [[:ss, 63, 20, "D"]], [154]),
      b("Guardian Chameleon", "Gothel's Tower, below the Summit", [[:sw, 424]], [203], [], [204]),
      b("Jinn Aladdin", "Helsa Desert", [[:ss, 49, 88, "D"]], [156]),
      b("Donkey King", "Snow White Castle, after Snow White", [[:ss, 55, 12, "D"]], [157]),
      b("Saint's Guardians", "Skeleton Maze, after 4 major bosses", [[:all, 202, 203]], [[193, "Ox"], [194, "Belior"]]),
      b("Iron Hans", "Skeleton Maze, after the Singing Bone", [[:ss, 75, 17, "D"]], [158]),
      b("Foolish Prince", "Skeleton Maze, after the Singing Bone", [[:ss, 142, 2, "D"]], [[244, "Prince"], [245, "Skeleton"]]),
      b("Clock Croc", "Empty Beach, after 3 major bosses", [[:sw, 543]], [237]),
      b("King Sinbad", "Hotel Poseidon, after 3 princesses", [[:ss, 77, 9, "D"]], [155]),
      b("Pinocchio", "Hotel Poseidon, upper floor", [[:sw, 453]], [191]),
      b("Lust Demon Satyr", "Tainted Bog", [[:sw, 564]], [248]),
      b("Hare & Tortoise Knights", "Secret Garden, if you met both on the way", [[:all, 60, 170]], [[180, "Hare"], [181, "Tortoise"]]),
      b("White Dragon Shirasu", "Secret Garden, only if you attack it", [[:ss, 94, 2, "D"]], [243]),
      b("Lord of Corruption", "Forest of Abandoned, after 4 princesses", [[:sw, 174]], [246]),
      b("Pumpkin Carriage", "Garden of Grief, the Lost Empire", [[:ss, 87, 16, "D"]], [140]),
      b("Knights of Sun & Wind", "Queen's Chamber, the Lost Empire", [[:sw, 422]], [[183, "Sun"], [184, "Wind"]]),
      b("Bandersnatch", "Finished Tea Party, Wonderland", [[:sw, 80]], [128]),
      b("Jabberwock", "Riverside Bank, Wonderland, only if you attack it", [[:sw, 495]], [247]),
      b("Shadowmoon Knight Oentius", "K'n-Yan, only if you attack him", [[:sw, 398]], [232]),
      b("Black Drake Caramille", "K'n-Yan, before the Black Court", [[:sw, 397]], [233]),
    ],
    :companions => [
      b("Little Match Girl", "Rotten Burg, only if Elma is lost", [[:ss, 27, 73, "A"]], [161]),
      b("Golden Goose", "Behemoth Ranch, only if you left Goose there", [[:sw, 159]], [212]),
      b("Holy Beast Jeanne", "The Lost Empire, only if she turned", [[:sw, 211]], [215]),
      b("Saint Catherine", "Cathedral, only if she turned", [[:sw, 158]], [195]),
      b("Torture Queen Elisabeth", "Forest of Abandoned, only if she turned", [[:sw, 164]], [216]),
      b("Red Hood", "Red Hood's House, only if you attack her", [[:sw, 309]], [[172, "Red Hood"], [173, "Poro"]]),
    ],
    :final => [
      b("Three Fairies", "Ending C: Holy Forest", [[:sw, 446]], [224, 225, 226]),
      b("Demonbeast Victoria", "Ending C: Holy Forest, only if you attack her", [[:ss, 128, 2, "D"]], [214]),
      b("Black Vanguard Lindamea", "Ending C: Gathering of Black Souls", [[:ss, 105, 9, "A"]], [210]),
      b("Mary Sue", "Ending C: End of the Journey", [[:ss, 106, 2, "A"]], [220], [221, 222]),
      b("Black Goat of the Woods", "Ending D: the last fight", [[:ss, 148, 2, "A"]], [234]),
    ],
  }

  # Given by an event after the fight instead of dropped.
  GIFTS = { "Beast Adam & La Belle" => 288, "Red Hood" => 304 }

  # These two depend on the story: Behemoth has more HP in the second place
  # you can meet it, and you may only have to fight one of the siblings.
  def self.enemies(boss)
    return boss.enemies if boss.enemies
    return [$game_switches[35] ? 127 : 122] if boss.name == "Behemoth"
    $game_switches[547] ? [299] : $game_switches[546] ? [300] : [[117, "Hansel"], [118, "Gretel"]]
  end

  def self.beaten?(boss)
    # Ending D also marks Baphomet as gone, without a fight.
    return $game_switches[557] && !$game_switches[530] if boss.name == "Black Judge Baphomet"
    boss.records.any? do |r|
      case r[0]
      when :sw  then $game_switches[r[1]]
      when :ss  then $game_self_switches[[r[1], r[2], r[3]]]
      when :all then r[1..-1].all? { |s| $game_switches[s] }
      end
    end
  end

  # Princesses you spared with a covenant.
  COVENANTS = { "Princess Rapunzel" => 431, "Princess Frog" => 434, "Princess Snow White" => 432,
                "Princess Little Mermaid" => 433, "Princess Cinderella" => 553 }

  def self.state(boss)
    return :beaten if beaten?(boss)
    return :gone if boss.name == "Hansel & Gretel" && $game_switches[548]   # their story ended without a fight
    COVENANTS[boss.name] && $game_switches[COVENANTS[boss.name]] ? :covenant : :open
  end

  # Beaten and total. The companion fights aren't part of it: you can avoid them.
  def self.count
    all = BOSSES[:story] + BOSSES[:optional]
    [all.count { |x| beaten?(x) }, all.size]
  end

  #--------------------------------------------------------------------------
  # * HP, weaknesses and drops, from the game's own enemies
  #--------------------------------------------------------------------------
  def self.enemy(id)
    Game_Enemy.new(0, id)   # with your difficulty stage applied
  end

  def self.number(n)
    n.to_i.to_s.reverse.scan(/\d{1,3}/).join(",").reverse
  end

  def self.hp_text(boss)
    list = enemies(boss)
    text = if list.size == 1 then number(enemy(list[0]).mhp)
           elsif list[0].is_a?(Array) then list.map { |id, n| "#{n} #{number(enemy(id).mhp)}" }.join(", ")
           else list.map { |id| number(enemy(id).mhp) }.join(" + ")
           end
    boss.refills.each { |id| text += ", then a new form with #{number(enemy(id).mhp)}" }
    text = text.sub("then a new form", "then forms").sub(", then a new form with", " and") if boss.refills.size > 1
    text
  end

  ELEMENTS = [nil, "Physical", "Absorb", "Fire", "Ice", "Lightning", "Water", "Earth",
              "Wind", "Holy", "Dark", "Axe", "Hellbreath"]

  # Every enemy id of the fight with a short name for the one it counts for.
  def self.parts(boss)
    (enemies(boss).map { |e| e.is_a?(Array) ? e : [e, "1st form"] } +
      boss.refills.map { |e| [e, "last form"] } + boss.forms.map { |e| [e, "later form"] })
  end

  # Elements whose damage passes the block: "Fire, Ice (Sage, Soldier)".
  def self.elements_text(boss)
    list = parts(boss)
    (1...ELEMENTS.size).map do |el|
      hit = list.select { |id, _| yield enemy(id).element_rate(el) }
      next if hit.empty?
      names = hit.map { |_, n| n }.uniq
      hit.size == list.size ? ELEMENTS[el] : "#{ELEMENTS[el]} (#{names.join(', ')})"
    end.compact.join(", ")
  end

  def self.weak_text(boss)
    weak = elements_text(boss) { |r| r > 1.0 }
    weak.empty? ? "Nothing special" : weak
  end

  def self.resist_text(boss)
    resist = elements_text(boss) { |r| r < 1.0 && r > 0.0 }
    immune = elements_text(boss) { |r| r <= 0.0 }
    parts = []
    parts << resist                if resist != ""
    parts << "Immune to #{immune}" if immune != ""
    parts.empty? ? "Nothing" : parts.join(". ")
  end

  # What it always drops, as [name, how many].
  def self.drops(boss)
    found = Hash.new(0)
    ids = boss.refills.empty? ? enemies(boss).map { |e| e.is_a?(Array) ? e[0] : e } : [boss.refills.last]
    ids.each do |id|
      $data_enemies[id].drop_items.each do |d|
        next unless d.kind > 0 && d.denominator == 1
        item = [nil, $data_items, $data_weapons, $data_armors][d.kind][d.data_id]
        found[short(item.name)] += 1 if item
      end
    end
    found[short($data_items[GIFTS[boss.name]].name)] += 1 if GIFTS[boss.name]
    found.to_a
  end

  # "Fairy-tale【Peter Pan】" as "Peter Pan (fairy tale)".
  def self.short(name)
    name =~ /\AFairy-tale\s*【(.+)】/ ? "#{$1} (fairy tale)" : name
  end

  def self.drops_text(boss)
    list = drops(boss).map { |n, c| c > 1 ? "#{n} ×#{c}" : n }
    list.empty? ? "Nothing for certain" : list.join(", ")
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
# ** Window_BossSummary
#==============================================================================
class Window_BossSummary < Window_Base
  def initialize
    super(0, 0, Graphics.width, fitting_height(1))
  end

  def set(hiding)
    contents.clear
    beaten, total = BossTracker.count
    change_color(normal_color)
    draw_text(0, 0, contents_width, line_height, "Bosses beaten #{beaten} / #{total}")
    change_color(system_color)
    draw_text(0, 0, contents_width, line_height, hiding ? "Shift: show beaten" : "Shift: hide beaten", 2)
    change_color(normal_color)
  end
end

#==============================================================================
# ** Window_BossPages
#==============================================================================
class Window_BossPages < Window_HorzCommand
  def window_width; Graphics.width; end
  def col_max;      BossTracker::PAGES.size; end

  def make_command_list
    BossTracker::PAGES.each { |label, sym| add_command(label, sym) }
  end

  # Up/Down belong to the list below.
  def cursor_down(wrap = false); end
  def cursor_up(wrap = false);   end
  def cursor_pagedown;           end
  def cursor_pageup;             end

  def process_handling;          end   # nor Enter: there's nothing to open
end

#==============================================================================
# ** Window_BossDetails - five lines about the chosen boss
#==============================================================================
class Window_BossDetails < Window_Base
  LABEL = 88   # width of the "Where" column

  def initialize
    super(0, 0, Graphics.width, fitting_height(5))
  end

  def set_text(text); end   # what a list calls on its help window
  def clear; contents.clear; end

  def boss=(boss)
    contents.clear
    return unless boss
    contents.font.size = 20
    [["Where", boss.where], ["HP", BossTracker.hp_text(boss)], ["Weak to", BossTracker.weak_text(boss)],
     ["Resists", BossTracker.resist_text(boss)], ["Drops", fit(BossTracker.drops_text(boss))]].each_with_index do |(label, text), i|
      change_color(system_color)
      draw_text(0, i * line_height, LABEL, line_height, label)
      change_color(normal_color)
      draw_text(LABEL, i * line_height, contents_width - LABEL, line_height, text)
    end
  end

  # A list that's too long for the line ends in "and more".
  def fit(text)
    return text if contents.text_size(text).width <= contents_width - LABEL
    list = text.split(", ")
    list.pop while list.size > 1 && contents.text_size(list.join(", ") + " and more").width > contents_width - LABEL
    list.join(", ") + " and more"
  end
end

#==============================================================================
# ** Window_BossList
#==============================================================================
class Window_BossList < Window_Selectable
  STATES = { :beaten => "Beaten", :covenant => "Covenant", :gone => "No fight", :open => "" }

  def initialize(y, height)
    @bosses = []
    super(0, y, Graphics.width, height)
  end

  def bosses=(list)
    @bosses = list
    self.oy = 0
    create_contents    # as tall as this list
    refresh
    select(0)
  end

  def item_max; @bosses ? @bosses.size : 0; end

  def draw_item(index)
    boss  = @bosses[index]
    state = BossTracker.state(boss)
    rect  = item_rect_for_text(index)
    change_color(normal_color)
    change_color(Color.new(140, 220, 150)) if state != :open
    draw_text(rect.x, rect.y, 24, rect.height, state == :open ? BossTracker::TODO_MARK : BossTracker::DONE_MARK)
    draw_text(rect.x + 28, rect.y, rect.width - 128, rect.height, boss.name)
    draw_text(rect, STATES[state], 2)
    change_color(normal_color)
  end

  def update_help
    @help_window.boss = @bosses[index]
  end

  # Left/Right belong to the pages above.
  def cursor_right(wrap = false); end
  def cursor_left(wrap = false);  end
end

#==============================================================================
# ** Scene_BossTracker
#==============================================================================
class Scene_BossTracker < Scene_MenuBase
  def start
    super
    @summary_window = Window_BossSummary.new
    @summary_window.viewport = @viewport
    @pages_window = Window_BossPages.new(0, @summary_window.height)
    @pages_window.viewport = @viewport
    @details_window = Window_BossDetails.new
    @details_window.viewport = @viewport
    @details_window.y = Graphics.height - @details_window.height
    y = @pages_window.y + @pages_window.height
    @list_window = Window_BossList.new(y, @details_window.y - y)
    @list_window.viewport = @viewport
    @list_window.help_window = @details_window
    @list_window.set_handler(:cancel, method(:return_scene))
    @hiding = false
    show
    @list_window.activate
  end

  def show
    @page = @pages_window.current_symbol
    @summary_window.set(@hiding)
    list = BossTracker::BOSSES[@page]
    @list_window.bosses = @hiding ? list.reject { |x| BossTracker.beaten?(x) } : list
  end

  def update
    super
    return if scene_changing?
    if Input.trigger?(:A)   # :A is Shift
      Sound.play_cursor
      @hiding = !@hiding
      show
    elsif @page != @pages_window.current_symbol
      show
    end
  end
end

#==============================================================================
# ** Hooks
#==============================================================================
class << Input
  alias bosstracker_input_update update
  def update
    bosstracker_input_update
    BossTracker.poll_key rescue nil
  end
end

class Scene_Map < Scene_Base
  alias bosstracker_update update
  def update
    bosstracker_update
    bosstracker_check_open
  end

  def bosstracker_check_open
    return unless BossTracker.requested?
    return if scene_changing?
    if $game_map.interpreter.running? || $game_message.busy?
      BossTracker.clear_request   # not during cutscenes / events
      return
    end
    return if $game_player.moving?     # wait until the step finishes
    BossTracker.clear_request
    Sound.play_ok
    SceneManager.call(Scene_BossTracker)
  end
end
