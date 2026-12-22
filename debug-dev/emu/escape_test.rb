# Always Escape with the game's own escape rules, against a much faster enemy.
require_relative '../config'
ARGV.replace([Cfg.mod('AlwaysEscape')]) if ARGV.empty?
require_relative 'harness'
class << AlwaysEscape; attr_accessor :on; def opt(n); n == :ENABLED ? @on : const_get(n); end; end
class << BattleManager; def process_abort; true; end; end   # don't leave the (missing) battle screen
class Game_Enemy; def agi; 9999; end; end
def tries(can_escape)
  (1..300).map { BattleManager.setup(134, can_escape, true); BattleManager.instance_variable_set(:@preemptive, false)
                 BattleManager.process_escape }.count(true)
end
srand(5)
AlwaysEscape.on = false
n = tries(true); check "off: escaping often fails (#{n} of 300 worked)", n < 200
AlwaysEscape.on = true
check "on: escaping always works", tries(true) == 300
BattleManager.setup(134, false, true)
check "on: fights you can't run from stay that way", !BattleManager.can_escape? && BattleManager.instance_variable_get(:@escape_ratio) < 1.0
finish
