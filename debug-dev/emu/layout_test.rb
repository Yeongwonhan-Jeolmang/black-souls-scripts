# Does all the text in the mods' screens fit? Widths are measured from the
# game's own font. The engine squeezes text that is too wide; up to 5% isn't
# noticeable, anything more is reported (20% for the longest item names).
require_relative 'harness'
SWITCHES = (127..145).to_a + [382, 383, 384, 391]
SWITCHES.each { |i| $game_switches[i] = true }
$game_party.gain_gold(99_999_999)
def tight(label)
  w = $WINDOWS.reject(&:disposed?).select { |x| x.contents }
  bad = w.map { |x| x.contents.ops.select { |o| o[0] == 'text' && o[5].strip.size > 0 && o[11] > o[3] * 1.05 }.map { |o| "#{o[5]} (#{o[11]} in #{o[3]})" } }.flatten.uniq
  off = w.select { |x| x.visible && (x.x < 0 || x.y < 0 || x.x + x.width > 640 || x.y + x.height > 480) }
  check "#{label}: text fits#{bad.empty? ? '' : ': ' + bad.first(6).join(' | ')}", bad.empty?
  check "#{label}: windows are on screen", off.empty?
  # What's drawn past the bottom of a window's picture never shows up.
  cut = w.map { |x| x.contents.ops.select { |o| o[0] == 'text' && o[5].strip.size > 0 && o[2] + o[4] > x.contents.height }.map { |o| "#{x.class}: #{o[5]}" } }.flatten
  check "#{label}: nothing is cut off at the bottom#{cut.empty? ? '' : ': ' + cut.first(4).join(' | ')}", cut.empty?
end
def open_scene(klass)
  $WINDOWS.clear; map_scene; SceneManager.call(klass); s = SceneManager.scene
  s.prepare(BonfireTeleport.destinations) if s.respond_to?(:prepare) && klass != Scene_ModMenu
  s.start; s
end
s = open_scene(Scene_ModMenu); tight("Mod Menu")
l = s.instance_variable_get(:@list)
ModMenu.entries.each_with_index { |e, i| l.select(i); tight("Mod Menu help, #{e.label}") }
ModMenu.entries.each_with_index { |e, i| next if e.options.empty?; l.select(i); s.on_options; o = s.instance_variable_get(:@options); e.options.each_index { |k| o.select(k); tight("options of #{e.label}") }; s.on_options_close }
s = open_scene(Scene_BonfireTeleport); tight("Bonfire Teleport")
s = open_scene(Scene_QuestTracker); tight("Quest Tracker")
[QuestTracker::WARNINGS.map { |w| [w.title, "Later", :plain, w.text] }, QuestTracker.rows(:princesses), QuestTracker.rows(:companions)].each_with_index do |rows, i|
  w = s.instance_variable_get(:@list_window)
  w.instance_variable_set(:@rows, rows); w.create_contents; w.refresh
  rows.each_index { |k| w.select(k); w.update_help; tight("Quest Tracker, #{QuestTracker::TABS[i][0]} line #{k + 1}") }
end
FairyTaleTracker.toggle_where
s = open_scene(Scene_FairyTaleTracker)
w = s.instance_variable_get(:@list_window)
FairyTaleTracker::TALES.each_index { |k| w.select(k); w.update_help; tight("Fairy Tale Tracker line #{k + 1}") }
FairyTaleTracker.toggle_where; w.update_help; tight("Fairy Tale Tracker, places hidden")
s = open_scene(Scene_BossTracker); tight("Boss Tracker")
BossTracker::BOSSES.each do |page, bosses|
  w = s.instance_variable_get(:@list_window); w.bosses = bosses
  bosses.each_index { |k| w.select(k); w.update_help; tight("Boss Tracker, #{bosses[k].name}") }
end
$game_variables[60] = 9; $game_switches[180] = false
s = open_scene(Scene_BossTracker)
w = s.instance_variable_get(:@list_window)
BossTracker::BOSSES[:story].each_index { |k| w.select(k); w.update_help; tight("Boss Tracker on the hardest stage, line #{k + 1}") }
$game_variables[60] = 0
[lambda {}, lambda { [111, 122, 118, 212, 214, 217, 156, 152, 180, 511, 492].each { |i| $game_switches[i] = true } },
 lambda { $game_party.gain_item($data_armors[131], 1); $game_variables[38] = 12; $game_switches[167] = true },
 lambda { [161, 162, 160, 211, 451, 557, 453].each { |i| $game_switches[i] = true }; $game_variables[46] = 32 },
 lambda { $game_switches[183] = true }].each_with_index do |change, n|
  change.call
  s = open_scene(Scene_EndingTracker)
  w = s.instance_variable_get(:@list_window)
  w.item_max.times do |k|
    w.select(k); tight("Ending Tracker, state #{n + 1}, line #{k + 1}")
    low = s.instance_variable_get(:@page_window).contents.ops.map { |o| o[0] == 'text' ? o[2] + o[4] : 0 }.max
    check "  and its page isn't cut off (#{low})", low <= 456
  end
end
[183, 167, 557].each { |i| $game_switches[i] = false }
s = open_scene(Scene_ChestFinder); tight("Chest Finder")
w = s.instance_variable_get(:@list_window)
w.item_max.times { |k| w.select(k); w.update_help; tight("Chest Finder line #{k + 1}") }
$game_map.setup(27); $game_player.moveto(37, 25); RouteFinder.origin = nil
s = open_scene(Scene_RouteFinder); w = s.instance_variable_get(:@list_window); pg = s.instance_variable_get(:@pages_window)
[:zone, :f, :b].each do |page|
  pg.select_symbol(page); s.show; tight("Route Finder, #{page}")
  w.item_max.times { |k| w.select(k); w.update_help; tight("Route Finder #{RouteFinder.target_name(w.target)}")
    d = s.instance_variable_get(:@details_window); check "Route Finder #{RouteFinder.target_name(w.target)}: details too long", false if d.instance_variable_get(:@line_y) > d.contents_height }
end
s = open_scene(Scene_WorldMap)
bad = WorldMap.shown.map { |id|
  s.instance_variable_set(:@picked, id); s.redraw
  s.instance_variable_get(:@bars).bitmap.ops.select { |o| o[0] == 'text' && o[11] > o[3] * 1.05 }.map { |o| o[5] }
}.flatten.uniq
check "World Map: text fits#{bad.empty? ? '' : ': ' + bad.join(' | ')}", bad.empty?
MessageBacklog.log.clear; MessageBacklog.add(:say, "Black Arbiter Hein", ["A line " * 30], "", 0); MessageBacklog.add(:choice, nil, ["Yes"], "", 0)
[lambda { $game_switches[167] = false }, lambda { $game_self_switches[[15, 10, "A"]] = true; $game_variables[38] = 99 }, lambda { $game_switches[167] = true }].each do |change|
  change.call; s = open_scene(Scene_RemoteEzwald); w = s.instance_variable_get(:@command_window)
  3.times { |i| w.select(i); s.update; tight("Remote Ezwald line #{i + 1}") }
end
ShopAnywhere::SELLERS.each { |x| ShopAnywhere.log[x.name] = true }
s = open_scene(Scene_ShopAnywhere); w = s.instance_variable_get(:@list_window)
check "Shop Anywhere: all nine listed, and the row to find an item", w.item_max == 10
w.item_max.times { |i| w.select(i); s.update; tight("Shop Anywhere line #{i + 1}") }
names = $data_weapons.compact.select { |x| !x.name.empty? && $game_party.members[0].equippable?(x) }.sort_by { |x| -x.name.size }
rings = $data_armors.compact.select { |x| x.etype_id == 4 && !x.name.empty? }.sort_by { |x| -x.name.size }
$data_skills.compact.select { |x| x.stype_id == 2 && x.name.size > 0 }.each { |x| Loadouts.hero.learn_skill(x.id) }
5.times { |i| Loadouts.sets[i] = { :gear => [[:w, names[i].id], nil, nil, nil] + rings[i * 4, 4].map { |r| [:a, r.id] }, :hide => [] } }
s = open_scene(Scene_ShopSearch); w = s.instance_variable_get(:@stock_window)
w.item_max.times { |i| w.select(i); s.update; tight("Shop search, #{w.item.name}") }
s = open_scene(Scene_ModMenu); l = s.instance_variable_get(:@list)
ModSettings.set(:mm_preset_1, ModMenu.now(ModMenu.entries)); ModSettings.set(:mm_preset_undo, ModMenu.now(ModMenu.entries))
7.times { s.turn(1); l.item_max.times { |i| l.select(i); tight("Mod Menu page #{s.instance_variable_get(:@page)}, #{l.entry.label}") } }
l.select(l.entries.index { |e| e.label == "My preset 1" }); s.on_options; tight("Mod Menu, own preset"); s.on_options_close
$game_system.instance_variable_set(:@route_guide, [:item, 27, 21, 5, 5]); $game_switches[69] = true; $game_variables[19] = 5; $game_variables[21] = 18
s = open_scene(Scene_RouteFinder); tight("Route Finder with every page"); RouteFinder.guide = nil; $game_switches[69] = false
s = open_scene(Scene_Loadouts); w = s.instance_variable_get(:@list_window)
5.times { |i| w.select(i); s.update; tight("Loadouts #{i + 1}") }
$game_party.gain_item(names[0], 1)
s.on_set; tight("Loadouts menu"); s.on_spells; tight("Loadouts spells"); s.on_spells_close; s.on_menu_close
$game_switches[69] = true; $game_variables[19] = 9_999_999; $game_variables[21] = 23; $game_variables[22] = $game_variables[23] = 5
[23, 18].each do |m|
  $game_variables[21] = m
  s = open_scene(Scene_RouteFinder); s.instance_variable_get(:@pages_window).select_symbol(:souls); s.show; tight("Route Finder, lost souls")
  wide = LostSouls::ZONES.map { |z, l| $game_variables[21] = l[0]; b = Bitmap.new(10, 10); b.font.size = 20; [b.text_size(LostSouls.text).width, z] }.max
  check "Lost Souls Marker: the longest line fits (#{wide[0]})", wide[0] < 640 - 30
end
$game_switches[69] = false
s = open_scene(Scene_MessageBacklog); tight("Message Backlog")
s = open_scene(Scene_SoulEditor); tight("Soul Editor")
c = s.instance_variable_get(:@command)
3.times { |i| c.select(i); s.on_command; s.instance_variable_get(:@amount).set_number(99_999_999); tight("Soul Editor amount"); s.on_amount_cancel }
ModSettings.set_opt(ItemGiver, :ALLOW_STORY_ITEMS, true)
s = open_scene(Scene_ItemGiver); tight("Item Giver")
ItemGiver.categories.each { |label, sym|
  w = s.instance_variable_get(:@list_window); w.category = sym
  seen = []
  ItemGiver.list(sym).each_index { |i| next unless i % 10 == 0; w.top_row = i; seen += w.contents.ops.select { |o| o[0] == 'text' && o[11] > o[3] * 1.2 }.map { |o| o[5] } }
  check "Item Giver, #{label}: names fit#{seen.empty? ? '' : ': ' + seen.uniq.first(5).join(' | ')}", seen.empty? }
finish
