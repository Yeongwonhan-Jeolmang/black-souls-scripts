# Keep Souls and the Soul Editor, using the game's real death event.
require_relative '../config'
ARGV.replace(%w[KeepSouls SoulEditor].map { |m| Cfg.mod(m) }) if ARGV.empty?
require_relative 'harness'
def die(gold)
  $game_party.gain_gold(gold - $game_party.gold)
  $game_variables[29], $game_variables[30], $game_variables[31] = 11, 20, 10   # respawn point
  $game_map.setup(18); $game_player.moveto(20, 30)
  $game_map.interpreter.setup($data_common_events[1].list.first(0) + [RPG::EventCommand.new(117, 0, [11]), RPG::EventCommand.new])
  run_event
end
def drops; [$game_switches[69]] + (223..297).map { |i| $game_switches[i] } + [19, 21, 22, 23].map { |i| $game_variables[i] }; end
class << KeepSouls; attr_accessor :on; def opt(n); n == :ENABLED ? @on : const_get(n); end; end

KeepSouls.on = false
check "the death event runs to the end", die(5000)
check "off: souls are dropped", $game_party.gold == 0 && $game_variables[19] == 5000 && $game_switches[69]
check "off: respawned at the bonfire", $game_map.map_id == 10
before = drops; deaths = $game_variables[39]
KeepSouls.on = true
die(700)
check "on: souls are kept", $game_party.gold == 700
check "on: souls dropped earlier are still there", drops == before
check "on: respawned, and the death still counts", $game_map.map_id == 10 && $game_variables[39] == deaths + 1
$game_map.interpreter.setup($data_common_events[32].list); run_event
check "on: picking up the old ones gives exactly those", $game_party.gold == 5700 && !$game_switches[69]
$game_map.interpreter.setup([RPG::EventCommand.new(125, 0, [1, 0, 700]), RPG::EventCommand.new]); run_event
check "on: paying souls elsewhere still works", $game_party.gold == 5000

SoulEditor.apply(:add, 250);    check "editor: add",    $game_party.gold == 5250
SoulEditor.apply(:remove, 1e6.to_i); check "editor: remove stops at 0", $game_party.gold == 0
SoulEditor.apply(:set, 123_456); check "editor: set", $game_party.gold == 123_456
SoulEditor.apply(:add, 99_999_999); check "editor: stops at the game's cap", $game_party.gold == 99_999_999
check "editor: enough digits for the cap", SoulEditor.digits == 8
finish
