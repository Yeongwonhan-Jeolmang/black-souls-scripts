# Ending Tracker: its answers against the game's own checks, with random
# progress: the fog in the Queen's Chamber (A or B) and the common event
# that decides which companions you can choose.
require_relative '../config'
ARGV.replace([Cfg.mod('EndingTracker')]) if ARGV.empty?
require_relative 'harness'
T = EndingTracker
QUEEN = load_data('Data/Map093.rvdata2').events[7].pages[3].list
check "the fog is there once Cinderella is beaten", load_data('Data/Map093.rvdata2').events[7].pages[3].condition.switch1_id == T::CINDERELLA
SW = T::COMPANIONS.map { |c| [c.joined] + c.lost }.flatten.compact
$game_switches[T::CINDERELLA] = true
srand 11
bad = 0; as = 0
120.times do |n|
  SW.each { |s| $game_switches[s] = false }
  T::COMPANIONS.each { |c| $game_switches[c.joined] = true if c.joined }
  $game_variables[38] = n % 3 == 0 ? 1 + rand(4) : 0
  rand(3).times { s = SW.sample; $game_switches[s] = !$game_switches[s] }
  $game_switches[442] = $game_switches[443] = false
  mine = [T.state(:a), T.state(:b)]
  play_event(QUEEN, 7) { $game_switches[442] || $game_switches[443] }
  a = $game_switches[442]; as += 1 if a
  bad += 1 unless (mine[0] == :ready) == a && (mine[1] == :ready) == !a
end
check "A or B: right every time (#{as} times A in 120)#{bad == 0 ? '' : ", #{bad} wrong"}", bad == 0 && as > 10

ITEMS = { "Leaf" => 218, "Dorothy" => 219, "Victoria" => 220, "Jeanne" => 221, "Goose" => 222, "Catherine" => 223, "Miranda" => 224, "Elma" => 225, "Elisabeth" => 226, "Red Hood" => 227 }
bad = []
60.times do
  SW.each { |s| $game_switches[s] = rand < 0.6 }
  T::COMPANIONS.each { |c| c.lost.each { |s| $game_switches[s] = rand < 0.2 }; $game_actors[c.actor].change_level(rand < 0.7 ? 99 : 40, false) }
  ITEMS.values.each { |i| $game_party.lose_item($data_items[i], 99) }
  play_event($data_common_events[17].list, 7)
  T::COMPANIONS.each { |c| bad << c.name if (T.state(c) == :ready) != ($game_party.item_number($data_items[ITEMS[c.name]]) > 0) }
end
check "companion endings: right every time#{bad.empty? ? '' : ": #{bad.uniq.join(', ')}"}", bad.empty?
$game_switches[T::CINDERELLA] = false
check "nothing is ready before Cinderella", T::COMPANIONS.none? { |c| T.state(c) == :ready } && T.state(:a) != :ready && T.state(:b) == :open

(1..600).each { |i| $game_switches[i] = false }; $game_variables[38] = 0
check "a new game: everything is still open", T.endings.all? { |_, pg, seen| T.state(pg) == :open && !seen }
$game_switches[162] = true
check "Victoria dead closes A and her own, not B", T.state(:a) == :closed && T.state(T::COMPANIONS[2]) == :closed && T.state(:b) == :open
$game_switches[162] = false; $game_variables[34] = 4
check "Elma, Jeanne and Catherine can be missed", %w[Elma Jeanne Catherine].all? { |n| T.state(T::COMPANIONS.find { |c| c.name == n }) == :closed }
$game_variables[34] = 0
$game_variables[38] = 2; s1 = T.state(:a); $game_switches[167] = true
check "Sins only close A once Ezwald is dead", s1 == :open && T.state(:a) == :closed
$game_switches[167] = false; $game_variables[38] = 0

# Ending D with Baphomet's own event
baph = lambda { |answer|
  $game_map.setup(133); ev = $game_map.events[7]
  play_event(ev.list, 7, answer) if ev.list }
3.times { baph.call(0) }
check "D: accepting her first request", $game_variables[66] == 1 && T.state(:d) == :open
[453, 543, 494, 172].each_with_index do |dead, i|
  $game_switches[dead] = true
  t = T.lines(:d).find { |l| l[1] =~ /Request #{i + 1}/ }
  check "  request #{i + 1} says to go and report", t[0] == false && t[1] =~ /report it/
  baph.call(0)
  check "  and is ticked after that", T.lines(:d).find { |l| l[1] =~ /Request #{i + 1}/ }[0] == true
  baph.call(0)
end
check "D: her last wish", $game_switches[558] && T.lines(:d).find { |l| l[1] =~ /last wish/ }[0] == true && T.state(:d) == :open
$game_switches[530] = true; $game_switches[557] = true
check "D: done after the ending", T.state(:d) == :done
$game_switches[530] = $game_switches[558] = false
check "D: closed if she was killed", T.state(:d) == :closed
$game_switches[183] = true
check "on the way to C, the others are closed", T.state(:c) == :ready && [:a, :b].all? { |x| T.state(x) == :closed }
$game_switches[304] = true
check "C: done afterwards, and the rest is judged as usual", T.state(:c) == :done && T.state(:b) == :open
finish
