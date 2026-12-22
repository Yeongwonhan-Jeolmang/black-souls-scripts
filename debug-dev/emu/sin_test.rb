# No Sin: every event step in the game that adds a Sin, run for real.
require_relative '../config'
ARGV.replace([Cfg.mod('NoSin')]) if ARGV.empty?
require_relative 'harness'
class << NoSin; attr_accessor :on, :item; def opt(n); n == :ENABLED ? @on : @item; end; end
V = NoSin::SIN_VARIABLE
def run(cmds); $game_map.interpreter.setup(cmds + [RPG::EventCommand.new], 0); run_event; $game_variables[V]; end

maps = Dir[Cfg::DATA_COPY + '/Map[0-9]*.rvdata2'].map { |f| load_data(f).events.values }.flatten.map(&:pages).flatten.map(&:list)
all  = (maps + $data_common_events.compact.map(&:list) + $data_troops.compact.map(&:pages).flatten.map(&:list)).flatten
sin  = all.select { |c| c.code == 122 && c.parameters[0] <= V && c.parameters[1] >= V }
adds = sin.select { |c| c.parameters[2] == 1 }.map { |c| RPG::EventCommand.new(122, 0, c.parameters) }
rest = sin.reject { |c| c.parameters[2] == 1 }.map { |c| c.parameters[2, 3] }.sort
check "the game only ever adds Sin, removes 1 (Ezwald) or resets it (new game+)", adds.size > 100 && rest == [[0, 0, 0], [2, 0, 1]]

NoSin.item = true
NoSin.on = false; $game_variables[V] = 0
check "off: all #{adds.size} places add a Sin", run(adds) == adds.size
NoSin.on = true;  $game_variables[V] = 3
check "on: none of them do, and old Sins stay", run(adds) == 3
check "on: Ezwald still removes one", run([RPG::EventCommand.new(122, 0, [V, V, 2, 0, 1])]) == 2
item = [RPG::EventCommand.new(117, 0, [NoSin::SINNER_EVENT])]
check "on: Soul of Sinner still adds one", run(item) == 3
NoSin.item = false
check "...unless that's switched off", run(item) == 3
check "on: other variables count as normal", (run([RPG::EventCommand.new(122, 0, [39, 39, 1, 0, 5])]); $game_variables[39] == 5)

# A whole kill from the real game: the merchant in the Holy Forest (50,000 souls).
NoSin.on = true; $game_variables[V] = 0; $game_switches[166] = false
page = load_data('Data/Map011.rvdata2').events[18].pages[2].list
kill = page.index { |c| c.code == 402 && c.parameters[1] == 'Kill' }
depth = page[kill].indent
body = page[(kill + 1)..-1].take_while { |c| c.indent > depth }.map { |c| RPG::EventCommand.new(c.code, c.indent - depth - 1, c.parameters) }
gold = $game_party.gold
$game_map.setup(11)
run(body)
check "on: killing the merchant still kills him and pays out, with no Sin", $game_switches[166] && $game_party.gold == gold + 50_000 && $game_variables[V] == 0
finish
