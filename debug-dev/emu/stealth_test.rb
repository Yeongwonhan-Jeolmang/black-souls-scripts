# Stealth Mode with the game's real map enemies: ordinary ones (the encounter
# script) and the Black Knight (the editor's "Approach" movement).
require_relative '../config'
ARGV.replace([Cfg.mod('StealthMode')]) if ARGV.empty?
require_relative 'harness'
def set(on); StealthMode.instance_variable_set(:@enabled, on); end
def dist(e); (e.x - $game_player.x).abs + (e.y - $game_player.y).abs; end
# Stand next to an enemy for a while; returns [did it chase, did it start a fight, closest it got].
def stand_by(map, id, gap, frames = 900)
  map_scene
  $game_map.setup(map)
  e = $game_map.events[id]
  spot = [[gap, 0], [-gap, 0], [0, gap], [0, -gap]].find { |dx, dy|
    (1..gap).all? { |i| x = e.x + dx <=> e.x; y = e.y + dy <=> e.y; $game_map.valid?(e.x + x * i, e.y + y * i) && [2, 4, 6, 8].any? { |d| $game_map.passable?(e.x + x * i, e.y + y * i, d) } && $game_map.events_xy(e.x + x * i, e.y + y * i).empty? } }
  return nil unless spot
  $game_player.moveto(e.x + spot[0], e.y + spot[1])
  chased = started = false
  from = dist(e); near = from
  frames.times do
    e.update
    chased ||= !!e.instance_variable_get(:@forming)
    near = [near, dist(e)].min
    started ||= e.starting
    break if started
  end
  [chased, started, near < from]
end
ids = lambda { |map, &want| $game_map.setup(map); $game_map.events.select { |_, e| want[e] }.map(&:first) }
symbol = lambda { |e| e.instance_variable_get(:@move_route) && e.trigger == 2 && e.instance_variable_get(:@move_route).list.any? { |c| c.code == 45 } }
srand(3)
tested = 0; off_hits = 0; on_hits = []
[2, 6, 18, 20, 25, 27, 37, 41, 63, 70].each do |map|
  ids.call(map, &symbol).first(6).each do |id|
    set(false); off = stand_by(map, id, 2) or next
    tested += 1; off_hits += 1 if off[0] || off[1]
    set(true);  on = stand_by(map, id, 2)
    on_hits << "map #{map} event #{id}" if on.any?
  end
end
check "off: ordinary enemies notice you or attack (#{off_hits} of #{tested})", tested >= 20 && off_hits >= tested * 0.9
check "on: none of those #{tested} notice, approach or attack#{on_hits.empty? ? '' : ": #{on_hits.first(4).join(', ')}"}", on_hits.empty?

$game_switches[64] = true
set(false); off = stand_by(25, 89, 3, 3000)
set(true);  on  = stand_by(25, 89, 3, 3000)
check "off: the Black Knight comes for you", off && (off[1] || off[2])
check "on: the Black Knight leaves you alone", on && on.none?
$game_switches[64] = false

# Switched on in the middle of a chase.
map, id = 20, 10
map, id = [2, 6, 25, 27].map { |m| ids.call(m, &symbol).map { |i| [m, i] } }.flatten(1).find { |m, i| set(false); r = stand_by(m, i, 2); r && r[0] }
set(false); stand_by(map, id, 2, 5); e = $game_map.events[id]
60.times { e.update; break if e.instance_variable_get(:@forming) }
was = e.instance_variable_get(:@forming); set(true)
x, y = e.x, e.y; 300.times { e.update }
check "switched on mid-chase: the enemy gives up", was && !e.instance_variable_get(:@forming) && (e.x - x).abs + (e.y - y).abs <= 1

# Walking into an enemy yourself still starts the fight.
$game_map.setup(map); e = $game_map.events[id]
$game_player.moveto(e.x, e.y + 1)
$game_player.start_map_event(e.x, e.y, [1, 2], true)
check "on: walking into an enemy still starts the fight", e.starting
e.clear_starting_flag

$game_player.moveto(e.x, e.y + 1)
e.check_event_trigger_touch(e.x, e.y + 1)
check "on: an enemy moving into you doesn't", !e.starting

$game_map.interpreter.clear
$game_player.update_symbol_opacity
see = $game_player.opacity
set(false); $game_player.update_symbol_opacity
check "see-through while on, solid again when off", see == 128 && $game_player.opacity == 255
check "Unseen Powder isn't touched", !$game_player.stealth? && !$game_switches[72]
finish
