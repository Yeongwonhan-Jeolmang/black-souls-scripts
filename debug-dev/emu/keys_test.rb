# Every screen, worked only by pressing keys, the way a player does. (Other
# tests call the windows directly, which can't tell when one window takes a
# key that was meant for another.)
require_relative 'harness'
require_relative 'real_keys'
class Scene_MenuBase; def create_background; end; def dispose_background; end; end
def key(*keys)
  keys.each do |k|
    s = SceneManager.scene
    $HELD = [k]; s.update; $HELD = []
    3.times { s.update if SceneManager.scene.equal?(s) }
  end
end
def show(klass)
  map_scene; $HELD = []; Input.update
  SceneManager.call(klass); s = SceneManager.scene
  s.prepare(BonfireTeleport.destinations) if klass == Scene_BonfireTeleport
  s.start; s
end
def win(s, name); s.instance_variable_get(name); end
def on_map?; SceneManager.scene.is_a?(Scene_Map); end
def settle(w); w.openness = w.openness > 0 ? 255 : 0; end
[127, 128, 129, 130, 131].each { |i| $game_switches[i] = true }

# Mod Menu
s = show(Scene_ModMenu); l = win(s, :@list); names = ModMenu.entries.map { |e| e.label }
key(*[:DOWN] * names.index("Keep Souls"))
was = KeepSouls.opt(:ENABLED); key(:C)
check "Mod Menu: Down and Enter switch Keep Souls", KeepSouls.opt(:ENABLED) != was
key(:C); check "  and Enter again switches it back", KeepSouls.opt(:ENABLED) == was
key(:DOWN, :UP); l.select(names.index("Infinite Flasks")); key(:RIGHT)
o = win(s, :@options); o.openness = 255; was = InfiniteFlasks.opt(:REFILL_ONLY); key(:C)
check "  Right opens the options, Enter changes one", InfiniteFlasks.opt(:REFILL_ONLY) != was
key(:C, :B); check "  Esc goes back to the list", l.active && !o.active && SceneManager.scene.equal?(s)
key(:B); check "  Esc closes it", on_map?
names.each_with_index do |n, i|
  next unless (e = ModMenu.entries[i]).action
  s = show(Scene_ModMenu); win(s, :@list).select(i); key(:C)
  check "  Enter opens #{n}", !SceneManager.scene.equal?(s) && !on_map?
end

# Route Finder
$game_map.setup(27); $game_player.moveto(37, 25); RouteFinder.origin = nil; RouteFinder.guide = nil
s = show(Scene_RouteFinder); key(:DOWN, :DOWN); t = win(s, :@list_window).target; key(:C)
check "Route Finder: Enter picks #{RouteFinder.target_name(t)} and closes", RouteFinder.guide == t && on_map?
g = RouteGuide.new; g.update
check "  then the arrow and the line are on the map (#{win(g, :@text)})", win(g, :@arrow).visible && win(g, :@line).visible && win(g, :@text).include?(RouteFinder.target_name(t))
s = show(Scene_RouteFinder)
check "  opened again, it's on the same place", win(s, :@list_window).target == t
key(:C); check "  Enter there stops it", RouteFinder.guide.nil? && !on_map?
[[:RIGHT, :f], [:RIGHT, :b], [:LEFT, :f]].each do |k, page|
  key(k); check "  #{k} turns to page #{page}", win(s, :@list_window).target[0] == page
end
key(:DOWN); t = win(s, :@list_window).target; key(:C)
check "  Enter works on the bonfires page", RouteFinder.guide == t && on_map?
s = show(Scene_RouteFinder); key(:B); check "  Esc closes it", on_map? && RouteFinder.guide == t
RouteFinder.guide = nil

# World Map
s = show(Scene_WorldMap); 60.times { s.update }
key(:RIGHT, :C); id = win(s, :@picked); key(:C)
check "World Map: Right, Enter, Enter guides you to #{WorldMap.areas[id].name}", on_map? && RouteFinder.guide == [:zone, RouteFinder.zone(id)]
RouteFinder.guide = nil

# Trackers
{ Scene_BossTracker => :@bosses, Scene_QuestTracker => :@rows }.each do |klass, list|
  s = show(klass); w = win(s, :@list_window); first = win(w, list); key(:DOWN, :C, :RIGHT)
  check "#{klass}: Right turns the page, also after Enter", win(w, list) != first && w.index == 0
  key(:DOWN); check "  Down moves", w.index == 1
  key(:B); check "  Esc closes it", on_map?
end
s = show(Scene_FairyTaleTracker); was = FairyTaleTracker.show_where?; key(:C)
check "Fairy Tale Tracker: Enter shows where", FairyTaleTracker.show_where? != was
key(:C, :B); check "  Esc closes it", on_map?
s = show(Scene_ChestFinder); was = win(s, :@hiding); key(:A); check "Chest Finder: Shift hides what's cleared", win(s, :@hiding) != was
key(:B); check "  Esc closes it", on_map?
s = show(Scene_EndingTracker); key(:DOWN, :DOWN); check "Ending Tracker: Down moves", win(s, :@list_window).index == 2
key(:B); check "  Esc closes it", on_map?

# Item Giver, Soul Editor, Bonfire Teleport
s = show(Scene_ItemGiver); key(:DOWN, :C, :DOWN, :C); item = win(s, :@list_window).item; n = win(s, :@number_window); n.openness = 255
had = $game_party.item_number(item); key(:UP, :C)
check "Item Giver: Enter gives 11 #{item.name}", $game_party.item_number(item) == had + 11
key(:B, :B); check "  Esc twice closes it", on_map?
s = show(Scene_SoulEditor); had = $game_party.gold; key(:C); win(s, :@amount).openness = 255; key(:LEFT, :LEFT, :UP, :C)
check "Soul Editor: Enter, Left, Left, Up, Enter adds 100", $game_party.gold == had + 100
key(:B); check "  Esc closes it", on_map?
$game_map.setup(10); $game_player.moveto(10, 19)
s = show(Scene_BonfireTeleport); $game_party.members[0].hp = 1; key(:C)
check "Bonfire Teleport: Enter on Rest here heals", $game_party.members[0].hp > 1 && SceneManager.scene.equal?(s)
key(:DOWN, :C); check "  Down, Enter travels", on_map? && $game_map.interpreter.running?
finish
