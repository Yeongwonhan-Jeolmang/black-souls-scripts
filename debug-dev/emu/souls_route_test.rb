# Lost Souls Marker, and Route Finder leading to the souls: dying with the
# game's own event, and walking back.
require_relative 'harness'
require_relative 'talk'
require_relative 'route_walk'
def win(s, n); s.instance_variable_get(n); end
def line_of(m); l = win(m, :@line); l && l.visible ? win(m, :@drawn) : nil; end
def tick(s, n = 1); n.times { Graphics.frame_count += 1; Input.update; s.update }; end
def die(map, x, y, gold)
  $game_party.gain_gold(gold - $game_party.gold)
  $game_variables[29], $game_variables[30], $game_variables[31] = 11, 20, 10
  $game_map.setup(map); $game_player.moveto(x, y)
  it = Game_Interpreter.new; it.setup($data_common_events[11].list)
  map_scene
  3000.times { it.update; $game_message.clear; $game_player.perform_transfer if $game_player.transfer?; $game_player.update if $game_player.move_route_forcing; break unless it.running? }
end
set(KeepSouls, false); L = LostSouls; m = nil
look = lambda { |*| m = LostSoulsMarker.new; m.update; m }
fresh(18, 20, 30); $game_switches[69] = false; $game_variables[19] = 0
look.call; check "nothing before you've died", line_of(m).nil? && win(m, :@arrow).nil?
RouteFinder.origin = [18, 27, 53]; die(18, 20, 30, 12_345)
check "after dying: #{L.text}", L.place == [18, 20, 30] && L.text.start_with?("12,345 lost souls in ") && $game_map.map_id == 10
look.call; check "  the line says it", line_of(m) == L.text
check "  no arrow on another map", win(m, :@arrow).nil?
check "  Route Finder remembers how you got there", RouteFinder.souls_from == [18, 27, 53] && RouteFinder.souls == [:souls, 18, 20, 30]
$game_map.setup(18); $game_player.moveto(27, 53); look.call
check "on their map: #{line_of(m)}, with an arrow", line_of(m).end_with?("on this map") && win(m, :@arrow).visible
b = win(m, :@arrow); check "  pointing the right way, on the screen", b.x.between?(0, 640) && b.y.between?(0, 480)
set(L, false, :SHOW_ARROW); set(L, false, :SHOW_LINE); m.update; check "  both can be switched off", !win(m, :@arrow).visible && line_of(m).nil?; set(L, true, :SHOW_ARROW); set(L, true, :SHOW_LINE)
RouteFinder.guide = RouteFinder.souls; m.update; check "  not twice while Route Finder leads you", !win(m, :@arrow).visible && line_of(m).nil?
g = RouteGuide.new; g.update
check "Route Finder: #{win(g, :@text)}", win(g, :@text) == "12,345 lost souls: on this map" && win(g, :@spot) == [20, 30]
$game_player.moveto(20, 31); g.instance_variable_set(:@map_id, nil); g.update; check "  still pointing when you stand next to them", RouteFinder.guide && win(g, :@spot) == [20, 30]
it = Game_Interpreter.new; it.setup($data_common_events[32].list); 50.times { it.update; $game_message.clear }
g.update; m.update
check "  picked up: #{win(g, :@text)}", win(g, :@text) == "You have your souls back" && RouteFinder.guide.nil? && $game_party.gold == 12_345 && line_of(m).nil?
300.times { g.update }; check "  and the line goes away", !win(g, :@line).visible
RouteFinder.origin = nil; die(18, 20, 30, 500); RouteFinder.guide = RouteFinder.souls; RouteFinder.origin = nil; die(19, 30, 40, 700); g.update
check "dying again on the way: it leads to the new ones", RouteFinder.guide == [:souls, 19, 30, 40] && $game_variables[19] == 700
RouteFinder.guide = nil; look.call; set(L, true, :AUTO_GUIDE); look.call; check "it doesn't start by itself for ones it has seen", RouteFinder.guide.nil?
die(18, 20, 31, 900); look.call; check "'Guide me right away': starts after a death", RouteFinder.guide == [:souls, 18, 20, 31]
RouteFinder.guide = nil; look.call; check "  only once: you can stop it", RouteFinder.guide.nil?; set(L, false, :AUTO_GUIDE)
die(23, 6, 14, 900); check "a map without a spot for them: #{L.text}", L.text.end_with?("gone for good")
die(18, 20, 31, 0); look.call; check "dying without souls: nothing to show", line_of(m).nil? && RouteFinder.souls.nil?

class Scene_MenuBase; def create_background; end; def dispose_background; end; end
fresh(10, 19, 20); sw(69); var(19, 12_345); var(21, 18); var(22, 20); var(23, 30)
SceneManager.call(Scene_WorldMap); s = SceneManager.scene; s.start; words = lambda { win(s, :@canvas).bitmap.ops.select { |o| o[0] == 'text' }.map { |o| o[5] } }
s.instance_variable_set(:@picked, 18); s.redraw; check "World Map: marked on the whole map", words.call.include?("12,345 souls")
s.open_area; s.redraw_area; check "  and on the area up close", words.call.include?("12,345 souls")
s.close_area; sw(69, false); s.redraw; check "  not once you have them", !words.call.include?("12,345 souls"); s.terminate

# Every map the marker says is fine really has the game's pickup, and only those.
real = Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].map { |f| f[/\d+(?=\.)/].to_i }.select do |id|
  e = load_data(sprintf('Data/Map%03d.rvdata2', id)).events
  fresh(id); var(19, 100); sw(69); var(21, id); var(22, 1); var(23, 1)
  c = Game_Interpreter.new; c.setup($data_common_events[33].list); 40.times { c.update }
  e.any? { |i, ev0| ev0.pages.any? { |pg| pg.list.any? { |x| x.code == 117 && x.parameters == [32] } } && begin; $game_map.refresh; n = page(i); n && ev0.pages[n - 1].list.any? { |x| x.code == 117 && x.parameters == [32] }; end }
end
mine = (1..150).select { |id| L.reachable?(id) }
check "it knows which maps you can pick them up on (#{mine.size}; #{(real - mine).inspect} #{(mine - real).inspect})", mine.sort == (real - [29]).sort

# Walking back: souls dropped anywhere you can walk to, from every bonfire.
fresh(10); open_everything; srand(3)
spots = Hash.new { |h, k| h[k] = [] }; RouteFinder::REACH.keys.each { |s| spots[s[0]] << s if L.reachable?(s[0]) }
def step_to(t, tile)
  return next_step(t) unless RouteFinder.here?(t)
  seen = ($walked[[$game_map.map_id, [$game_player.x, $game_player.y]]] ||= flood([$game_player.x, $game_player.y]))
  # These have jumps inside the map that this walk doesn't know (as in route_walk).
  seen[tile[0] + tile[1] * $game_map.width] || [75, 79, 72, 82, 81].include?($game_map.map_id) ? :here : :wrong_part
end
good = 0; none = []; lost = []; drops = 0
from = [STARTS[0], STARTS[5], STARTS[12]]
spots.each do |map, list|
  (RouteFinder::SPLIT.include?(map) ? list : [list.sample]).each do |o|
    goto(o); w = $game_map.width; exits = RouteFinder::EXITS.select { |e| e[0] == map }.map { |e| e[1] }.flatten(1)
    seen = $walked[[map, o[1, 2]]] ||= flood(o[1, 2])
    tiles = seen.keys.map { |k| [k % w, k / w] } - exits
    next if tiles.size < 5
    2.times do
      tile = tiles.sample; drops += 1
      sw(69); var(19, 100); var(21, map); var(22, tile[0]); var(23, tile[1]); RouteFinder.souls_from = o; t = RouteFinder.souls
      from.each do |s|
        at = s; hops = 0
        while at.is_a?(Array) && hops < 60
          goto(at); at = step_to(t, tile); hops += 1
        end
        at == :here ? good += 1 : [:none, :closed].include?(at) ? none << [NAMES[map], s] : lost << [map, o, tile, s, at.is_a?(Array) ? :circles : at]
      end
    end
  end
end
check "#{drops} drops, from 3 bonfires each: #{good} ways walked, never to the wrong part#{lost.empty? ? '' : ": #{lost.size} " + lost.first(4).inspect}", lost.empty? && good > 200
puts "        no way on foot: #{none.map { |x| x[0] }.uniq.inspect} (#{none.size})"
finish
