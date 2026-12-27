# The newer parts of Chest Finder, Shop Anywhere, Choice Notes and the Mod
# Menu, with the game's own data and real key presses.
require_relative 'harness'
require_relative 'real_keys'
require_relative 'talk'
require_relative 'route_walk'
class Scene_MenuBase; def create_background; end; def dispose_background; end; end
def win(s, n); s.instance_variable_get(n); end
def key(*keys); keys.each { |k| s = SceneManager.scene; next if s.is_a?(Scene_Map); $HELD = []; Input.update; $HELD = [k]; s.update; $HELD = []; 3.times { s.update if SceneManager.scene.equal?(s) } }; end
def show(klass); map_scene; $HELD = []; Input.update; SceneManager.call(klass); s = SceneManager.scene; s.start; s; end
def on_map?; SceneManager.scene.is_a?(Scene_Map); end
def texts(w); w.contents.ops.select { |o| o[0] == 'text' }.map { |o| o[5] }; end
C = ChestFinder; RF = RouteFinder

puts "Chest Finder: the nearest one"
fresh(10); open_everything; srand(8)
def next_to?(t)
  seen = ($walked[[$game_map.map_id, [$game_player.x, $game_player.y]]] ||= flood([$game_player.x, $game_player.y])); w = $game_map.width
  [[0, 0], [0, 1], [0, -1], [1, 0], [-1, 0]].any? { |a, b| seen[t[3] + a + (t[4] + b) * w] } || [75, 79, 72, 82, 81].include?($game_map.map_id)
end
# Collects them one after the other, always the nearest, walking there.
def collect(start, most)
  goto(start); got = []; wrong = []
  most.times do
    t = C.nearest or break
    wrong << [t, :twice] if got.include?(t)
    hops = 0
    until RF.here?(t) || hops > 60
      kind, path, = RF.route(t)
      if kind != :open
        f = RF.from_bonfire(t) or (wrong << [t, kind]; break)
        goto(RF::BONFIRES.find { |b| b[0] == f[0] }[1, 3])
        break if RF.here?(t)
        kind, path, = RF.route(t)
        (wrong << [t, kind, :bonfire]; break) unless kind == :open
      end
      (wrong << [t, :exit]; break) unless walkable?(path[0]) || [75, 79, 72, 82, 81].include?($game_map.map_id)
      goto(RF.leads_to(path[0])); hops += 1
    end
    wrong << [t, :cant_reach, [$game_map.map_id, $game_player.x, $game_player.y]] unless $game_map.map_id == t[1] && next_to?(t)
    got << t; $game_self_switches[[t[1], t[2], "A"]] = true; $game_switches[34] = true if [71, 74].include?(t[1])   # those two go by a switch
  end
  [got, wrong]
end
RF::BONFIRES.each { |b| $game_switches[b[4]] = true }
got, wrong = collect(STARTS[0], 600)
left = C.zones.inject(0) { |s, z| s + z.left }
check "from the first bonfire, #{got.size} collected one after the other, each walked to#{wrong.empty? ? '' : ": #{wrong.size} " + wrong.first(5).inspect}", wrong.empty? && got.size > 350
puts "        still left: #{left} #{C::ZONES.map { |n, l| l.map { |m| C.left_on(m).map { |e| [m, e] } } }.flatten(2).inspect}"
check "  the Mimics came last", got.last(C::MIMICS.size + 2).count { |t| C::MIMICS.include?(t[1, 2]) } == got.count { |t| C::MIMICS.include?(t[1, 2]) }
fresh(10); open_everything; RF::BONFIRES.each { |b| $game_switches[b[4]] = true }
far = 0
STARTS.sample(8).each do |s|
  goto(s); t = C.nearest; mine = RF.route(t)
  mine = mine[0] == :here ? 0 : mine[1] ? mine[1].size : 99
  other = RF::ZONES.map { |_, l| l }.flatten.select { |m| (C.left_on(m) - C::MIMICS.select { |a, _| a == m }.map(&:last)).any? }.map { |m| r = RF.route([:items, { m => C.left_on(m) }]); r[0] == :here ? 0 : r[0] == :open ? r[1].size : 99 }.min
  far += 1 if mine > other + 2
end
check "  nothing is clearly nearer than what it picks", far == 0

fresh(27, 37, 25); RF.origin = nil; RF.guide = nil
s = show(Scene_ChestFinder); l = win(s, :@list_window)
check "the first row: #{texts(l)[0]}", l.index == 0 && texts(l)[0].include?("Nearest")
key(:C); t = RF.guide; g = RouteGuide.new; g.update
check "  Enter starts the Route Finder: #{win(g, :@text)}", on_map? && t && t[0] == :item && win(g, :@text).start_with?(RF.target_name(t))
s = show(Scene_RouteFinder); check "  Route Finder has a page for it", win(s, :@list_window).target == t; key(:B)
s = show(Scene_ChestFinder); key(:C); check "  Enter once more stops it", RF.guide.nil? && !on_map?
z = C.zones.index { |x| x.name == "Sewers" }; win(s, :@list_window).select(z + 1); key(:C)
check "  Enter on a zone: the nearest one there", on_map? && RF.guide && C::ZONES.assoc("Sewers")[1].include?(RF.guide[1])
t = RF.guide; $game_map.setup(t[1]); $game_player.moveto(t[3], t[4] + 1); RF.origin = nil; g.update
check "  next to it, still pointing (#{win(g, :@text)})", RF.guide == t && win(g, :@spot) == t[3, 2]
$game_self_switches[[t[1], t[2], "A"]] = true; 11.times { g.update }; check "  taken: #{win(g, :@text)}", RF.guide.nil? && win(g, :@text) == "That's the one"
C::ZONES.assoc("Dungeon")[1].each { |m| C.all_on(m).each { |e| $game_self_switches[[m, e, "A"]] = true } }
s = show(Scene_ChestFinder); z = C.zones.index { |x| x.name == "Dungeon" }; win(s, :@list_window).select(z + 1); key(:C)
check "  a cleared zone: stays open and says so", !on_map? && RF.guide.nil? && texts(win(s, :@help_window)).join.include?("Nothing left")
key(:A, :A, :B); check "  Shift and Esc as before", on_map?

puts "Shop Anywhere: finding an item"
fresh(27); s = show(Scene_ShopAnywhere); check "without a shop there's no such row", win(s, :@list_window).item_max == 0; key(:B)
sw(13); ss(11, 18, "B"); sw(89); ss(10, 26, "A"); sw(111); sw(106); sw(214); ss(119, 7, "B"); ss(57, 20, "A"); var(11, 12); ShopAnywhere.log["Sinful Donell"] = true
stock = ShopAnywhere.stock; all = Hash.new { |h, k| h[k] = [] }
ShopAnywhere.open_shops.each { |x, g| next unless g; g[0].each { |k, id, sp, pr, _| i = [$data_items, $data_weapons, $data_armors][k][id]; all[i] << [sp == 0 ? i.price : pr, x.name] if i && !i.name.empty? } }
check "all #{stock.size} things on sale are listed", stock.map { |i, _| i }.sort_by { |i| [i.class.name, i.id] } == all.keys.sort_by { |i| [i.class.name, i.id] } && stock.size > 40
check "  each with who sells it cheapest", stock.all? { |i, w| w[0][0] == all[i].map(&:first).min && all[i].include?([w[0][0], w[0][1].name]) && w.map { |x| x[1].name }.uniq.sort == all[i].map(&:last).uniq.sort }
puts "        sold by more than one: #{stock.select { |_, w| w.size > 1 }.map { |i, w| "#{i.name} (#{w.map { |c, x, _| "#{x.name} #{c}" }.join(', ')})" }.first(6).join('; ')}"
$game_party.gain_gold(1_000_000)
s = show(Scene_ShopAnywhere); key(:UP, :C); s2 = SceneManager.scene; check "Up, Enter opens it", s2.is_a?(Scene_ShopSearch); s2.start
l = win(s2, :@stock_window); key(:RIGHT); check "  Right goes to the next letter (#{stock[0][0].name[0, 1]} to #{l.item.name[0, 1]})", l.item.name[0, 1].downcase != stock[0][0].name[0, 1].downcase
key(:LEFT); check "  Left back", l.index == 0; key(:LEFT); check "  and round to the last", l.item.name[0, 1].downcase == stock.last[0].name[0, 1].downcase
key(:RIGHT, :DOWN, :DOWN); w = l.ways[0]; i = l.item; key(:C)
check "  Enter opens the shop of #{w[1].name} for #{i.name}", SceneManager.scene.is_a?(Scene_Shop) && win(SceneManager.scene, :@goods).any? { |k, id, *_| [$data_items, $data_weapons, $data_armors][k][id] == i }
s = SceneManager.scene; s.start; s.return_scene; s2 = SceneManager.scene; s2.start; check "  Esc goes back to the same item", s2.is_a?(Scene_ShopSearch) && win(s2, :@stock_window).item == i
key(:B); s = SceneManager.scene; s.start; check "  then to the sellers, then out", s.is_a?(Scene_ShopAnywhere) && (key(:B); on_map?)

puts "Choice Notes: no spoilers"
[NoHScenes, NoSin, SkeletonKey, NoDeadlines, LoyalCompanions, KeepLevelling].each { |m| set(m, false) }
fresh(10); $game_party.gain_gold(100_000)
every = lambda do
  out = {}
  Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].sort.each { |f| m = f[/\d+(?=\.)/].to_i
    load_data(f).events.each { |id, e| e.pages.each_with_index { |q, pg| q.list.each_with_index { |c, n|
      next unless c.code == 102
      it = Game_Interpreter.new; { :@map_id => m, :@event_id => id, :@list => q.list, :@index => n }.each { |a, b| it.instance_variable_set(a, b) }
      ChoiceNotes.notes = {}; ChoiceNotes.read_choices(it, c.parameters); ChoiceNotes.notes.each { |t, x| out[[m, id, pg, n, t]] = x.map(&:first) } } } } }
  out
end
full = every.call; set(ChoiceNotes, true, :NO_SPOILERS); few = every.call; set(ChoiceNotes, false, :NO_SPOILERS)
odd = few.values.flatten.uniq.reject { |t| t =~ /\A(-[\d,]+ souls|[+-]\d+ Sins?|Starts a fight|- .+|and \d+ more)\z/ }
check "only costs, Sins and fights in #{few.size} notes (#{full.size} without it)#{odd.first(4).inspect unless odd.empty?}", odd.empty? && few.size > 100 && few.size < full.size
lost = full.reject { |k, x| kept = x.select { |t| t =~ /\A(-[\d,]+ souls|[+-]\d+ Sins?|Starts a fight)\z/ }; (kept - (few[k] || [])).empty? }
check "  and none of those left out", lost.empty?

puts "Mod Menu: groups and presets"
all = ModMenu.entries; listed = ModMenu::GROUPS.map { |_, l| l }.flatten
check "every mod is in one group", listed.sort == all.map(&:label).sort
Scene_ModMenu::LAST[0] = 0; s = show(Scene_ModMenu); l = win(s, :@list); pages = win(s, :@names)
check "opens on All", l.item_max == all.size
key(:R); check "W: Cheats", l.entry.label == "God Mode" && l.item_max == ModMenu::GROUPS[0][1].size
key(:DOWN); l.select(l.entries.index { |e| e.label == "Keep Souls" }); was = KeepSouls.opt(:ENABLED); key(:C); check "  Enter switches a mod there", KeepSouls.opt(:ENABLED) != was; key(:C)
key(:B); s = show(Scene_ModMenu); check "  opened again, on the same page", win(s, :@page) == 1
key(:L, :L); l = win(s, :@list); check "Q, Q: Presets", win(s, :@page) == pages.size - 1 && l.entry.label == "Normal"
state = lambda { ModMenu.now(ModMenu.entries) }; row = lambda { |n| l.select(l.entries.index { |e| e.label == n }) }
before = state.call; hs = NoHScenes.opt(:ENABLED); opt = NoSin.opt(:SOUL_OF_SINNER)
row["Cheats"]; key(:C); check "Cheats: all of them on", (ModMenu::CHEATS + ModMenu::STORY_MODS).all? { |n| state.call[n] } && NoSin.opt(:ENABLED) && GodMode.enabled?
check "  its row says so", l.entry.state == "Now" && l.entry.label == "Cheats"
row["Undo"]; key(:C); check "Undo: as it was", state.call == before
row["Normal"]; key(:C); fr = state.call; check "Normal: no cheats, no Story mods, the rest on", fr.all? { |n, v| v == !(ModMenu::CHEATS + ModMenu::STORY_MODS).include?(n) }
row["My preset 1"]; KeepSouls.respond_to?(:x); set(KeepSouls, true); key(:C); mine = state.call; check "My preset 1: Enter saves what's on now", ModSettings.get(:mm_preset_1) == mine && l.entry.label == "My preset 1"
row["Plain game"]; key(:C); check "Plain game: everything off", state.call.values.none?
check "  No H-Scenes, the hotkeys and options aren't touched", NoHScenes.opt(:ENABLED) == hs && ModMenu.hotkeys? && NoSin.opt(:SOUL_OF_SINNER) == opt
row["My preset 1"]; key(:C); check "My preset 1 again: back to what was saved", state.call == mine
ModSettings.instance_variable_set(:@data, nil); check "  also after a restart", ModSettings.get(:mm_preset_1) == mine
key(:RIGHT); o = win(s, :@options); o.openness = 255; set(KeepSouls, false); key(:C); check "  its options: save over it", ModSettings.get(:mm_preset_1)["Keep Souls"] == false && l.active
row["My preset 1"]; key(:RIGHT); o.openness = 255; key(:DOWN, :C); check "  and empty it", ModSettings.get(:mm_preset_1).nil? && l.entry.state == "Empty"
row["Story mods"]; key(:C); check "Story mods: on, no cheats", ModMenu::STORY_MODS.all? { |n| state.call[n] } && ModMenu::CHEATS.none? { |n| state.call[n] }
row["Normal"]; key(:C, :B); check "Esc closes it", on_map?; Scene_ModMenu::LAST[0] = 0
finish
