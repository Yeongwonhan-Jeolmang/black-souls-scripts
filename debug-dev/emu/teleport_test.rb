# Bonfire Teleport: every bonfire, compared with the game's own warp.
require_relative '../config'
ARGV.replace([Cfg.mod('BonfireTeleport')]) if ARGV.empty?
require_relative 'harness'
SWITCHES = (127..145).to_a + [382, 383, 384, 391]
check "nothing lit: nothing listed", BonfireTeleport.destinations.empty?
SWITCHES.each { |i| $game_switches[i] = true }
$game_map.interpreter.setup($data_common_events[8].list); run_event
game = $data_items.compact.select { |i| i.itype_id == 2 && $game_party.item_number(i) > 0 }.map(&:name).sort
$game_map.interpreter.setup($data_common_events[9].list); run_event
all = BonfireTeleport.destinations
check "all 23 bonfires found, the same ones the game lists", all.size == 23 && all.map(&:name).sort == game
$game_switches[127] = false
check "an unlit bonfire isn't listed", BonfireTeleport.destinations.size == 22
$game_switches[127] = true

all.each do |d|
  $game_map.setup(18); $game_player.moveto(20, 30)
  $game_switches[22] = $game_switches[64] = $game_switches[78] = $game_switches[72] = true
  $game_party.members[0].hp -= 1 if $game_party.members[0].hp > 1
  hp = $game_party.members[0].hp
  move = d.list.find { |c| c.code == 201 }.parameters
  BonfireTeleport.travel(d)
  done = run_event
  p = $game_player
  ok = done && [$game_map.map_id, p.x, p.y] == move[1, 3] &&
       [31, 29, 30].map { |v| $game_variables[v] } == move[1, 3] &&       # new respawn point
       $game_switches[22] && ![64, 78, 72].any? { |s| $game_switches[s] } &&
       hp == $game_party.members[0].hp && $game_map.screen.brightness == 255
  near = $game_map.events.values.any? { |e| (e.x - p.x).abs + (e.y - p.y).abs <= 2 && e.instance_variable_get(:@event).pages.any? { |pg| pg.list.any? { |c| c.code == 117 && c.parameters[0] == 1 } } }
  check "#{d.name}: arrives#{near ? ' beside the bonfire' : ''}, respawn set, invaders gone", ok
end
check "leaves no list entries in the bag", $data_items.compact.none? { |i| i.itype_id == 2 && $game_party.item_number(i) > 0 }

$game_map.setup(18)
check "open in the Forest of Abandoned", !BonfireTeleport.blocked?
{ 98 => 'prologue', 99 => 'prologue', 123 => 'ending', 128 => 'C route', 105 => 'C route', 147 => 'D route', 112 => 'Room of Reminiscence' }.each do |id, what|
  $game_map.setup(id)
  check "closed in map #{id} (#{what})", BonfireTeleport.blocked?
end
$game_map.setup(18)
BonfireTeleport::BLOCK_SWITCHES.each { |s| $game_switches[s] = true; check("closed while switch #{s} is on", BonfireTeleport.blocked?); $game_switches[s] = false }
$game_system.menu_disabled = true;  check "closed while the menu is disabled", BonfireTeleport.blocked?
$game_system.menu_disabled = false
# Every map with an ordinary bonfire must allow it.
shut = SWITCHES && Dir['Data/Map[0-9]*.rvdata2', Cfg::DATA_COPY + '/Map[0-9]*.rvdata2'].map { |f| f[/(\d+)\.rvdata2/, 1].to_i }.uniq.select { |id|
  id != 29 && BonfireTeleport.blocked_map?(id) && load_data(sprintf('Data/Map%03d.rvdata2', id)).events.values.any? { |e| e.pages.any? { |pg| pg.list.any? { |c| c.code == 117 && c.parameters[0] == 1 } } } }
check "every area with a warp bonfire allows it", shut.empty?
finish
