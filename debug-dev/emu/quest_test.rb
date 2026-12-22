# Sin & Quest Tracker: each warning is checked against the game event that
# causes the loss it warns about.
require_relative '../config'
ARGV.replace([Cfg.mod('QuestTracker')]) if ARGV.empty?
require_relative 'harness'
Q = QuestTracker
S = $game_switches; V = $game_variables
def reset(sw = [], vars = {})
  (1..600).each { |i| S[i] = false }; [34, 38, 11].each { |i| V[i] = 0 }
  S[16] = true; sw.each { |i| S[i] = true }; vars.each { |k, v| V[k] = v }
end
def state(n); Q.companion_state(Q.companion(n)); end
def warned(id); r = Q.warnings.find { |w, _| w.id == id }; r && (r[1] ? :now : :later); end
def ev(map, id, page); load_data(sprintf('Data/Map%03d.rvdata2', map)).events[id].pages[page]; end
def run(list); $game_map.interpreter.setup(list, 0); run_event; end
NAMES = { 'Leaf' => 218, 'Dorothy' => 219, 'Victoria' => 220, 'Jeanne' => 221, 'Goose' => 222, 'Catherine' => 223, 'Miranda' => 224, 'Elma' => 225, 'Elisabeth' => 226, 'Red Hood' => 227 }

reset
check "new game: only Leaf is with you", Q::COMPANIONS.select { |c| Q.companion_state(c) == :joined }.map(&:name) == ['Leaf']
# The game builds its own list of companions in common event 17 (level 99 only).
[13, 19, 18, 12, 17, 16, 15, 21, 28, 20].each { |a| $game_actors[a].instance_variable_set(:@level, 99) }
reset; Q::COMPANIONS.each { |c| S[c.joined] = true }
run($data_common_events[17].list)
listed = lambda { NAMES.select { |_, id| $game_party.item_number($data_items[id]) > 0 }.keys.sort }
check "all joined: the same 10 the game lists", listed.call == NAMES.keys.sort && Q::COMPANIONS.all? { |c| Q.companion_state(c) == :joined }
bad = []
Q::COMPANIONS.each do |c|
  next if c.lost.empty?
  reset; Q::COMPANIONS.each { |x| S[x.joined] = true }; S[c.lost[0]] = true
  NAMES.each_value { |id| $game_party.lose_item($data_items[id], 99) }
  run($data_common_events[17].list)
  bad << c.name if listed.call.include?(c.name) || state(c.name) != :lost
end
check "a dead companion is lost here and gone from the game's list#{bad.empty? ? '' : ": #{bad.join(', ')}"}", bad.empty?
NAMES.each_value { |id| $game_party.lose_item($data_items[id], 99) }

reset([], 11 => 1)
w = warned(:victoria1); run(ev(27, 58, 0).list)
check "Victoria: warned, then lost by entering Fort Ivern too early", w == :now && state('Victoria') == :lost && !warned(:victoria1)
reset([42]);      check "Victoria: warned before the Knight in Armor", warned(:victoria2) == :now && !warned(:victoria1)
reset([42, 122]); check "Victoria: no warning once she's with you", !warned(:victoria1) && !warned(:victoria2)

reset([], 11 => 3); a = warned(:goose1); V[11] = 4
check "Goose: warned at 3 bosses, lost at 4", a == :now && state('Goose') == :lost && ev(37, 55, 4).condition.variable_value == 4
reset([124, 125], 11 => 6); check "Goose: safe once freed", state('Goose') == :open && !warned(:goose1)
S[149] = true; check "Goose: tent warning", warned(:goose2) == :now

reset([46, 106]); check "Elma: Pied Piper warning is urgent", warned(:elma1) == :now
S[73] = true;     check "...and gone once he's beaten", !warned(:elma1)
V[34] = 3; a = warned(:elma2); V[34] = 4
check "Elma and Jeanne: warned at 3 princesses, lost at 4", a == :now && state('Elma') == :lost && state('Jeanne') == :lost && ev(27, 73, 0).condition.variable_value == 4 && ev(119, 7, 5).condition.variable_value == 4

reset([212, 214], 38 => 10)
a, b = warned(:catherine2), warned(:jeanne2)
map_scene; $game_map.setup(18)
list = $data_common_events[1].list
i = list.index { |c| c.code == 111 && c.parameters[1] == 38 }; d = list[i].indent
run(list[i..-1].take_while { |c| c.indent > d || c.equal?(list[i]) }.map { |c| RPG::EventCommand.new(c.code, c.indent - d, c.parameters) } + [RPG::EventCommand.new])
check "Catherine: warned, then lost by warping with 10 Sins", a == :now && state('Catherine') == :lost
run(ev(10, 30, 1).list)
check "Jeanne: warned, then lost by talking to her with 10 Sins", b == :now && state('Jeanne') == :lost

reset([200, 201, 212], 34 => 3); a = warned(:catherine1); V[34] = 4; run(ev(67, 6, 0).list)
check "Catherine: warned, then lost at the Cathedral after 4 princesses", a == :now && state('Catherine') == :lost

reset([155]); check "Elisabeth: warned about her reward", warned(:elisabeth1) == :now
S[157] = true; check "...any other reward means she won't join", state('Elisabeth') == :lost
reset([156, 155, 408]); a = warned(:elisabeth2); S[404] = S[403] = true
check "Elisabeth: warned about Red Hood's question, then about warping", a == :now && warned(:elisabeth3) == :now
S[407] = true; check "...and lost after that warp", state('Elisabeth') == :lost
reset([189]); check "locked up shows as locked up", state('Dorothy') == :jailed

reset([178, 434], 34 => 2)
check "princesses: beaten, covenant and not yet", Q::PRINCESSES.map { |p| Q.princess_state(p) } == [:beaten, :covenant, :open, :open, :open]

reset; Q.forget_alerts; $shown = []
class << QuestBanner; def show(t); $shown << t; end; end
Q.check_alerts; S[42] = true; Q.check_alerts; Q.check_alerts
check "banner: once, when a warning turns urgent", $shown == ["! Victoria: before the Knight in Armor"]
Q.forget_alerts; Q.check_alerts
check "banner: not for what was already urgent in a loaded save", $shown.size == 1
finish
