# Pickup Fix: summon in battle, go back to the map, pick something up.
# With and without the mod, using the game's own scripts and events.
require_relative '../config'
ARGV.replace([Cfg.mod('PickupFix')]) if ARGV.empty?
require_relative 'harness'

def run_event(list)
  i = Game_Interpreter.new
  i.setup(list)
  2000.times { break unless i.running?; $game_message.clear; i.update }
end

def pick_up
  list = [RPG::EventCommand.new(126, 0, [1, 0, 0, 1]), RPG::EventCommand.new(0, 0, [])]
  before = $game_party.item_number($data_items[1])
  run_event(list)
  w = $game_temp.streffect.last
  [w && w.y, $game_party.item_number($data_items[1]) - before]
end

# The part of the map's sprites that deals with these messages.
def map_starts; $game_temp.streffect.nil? || Spriteset_Map.allocate.create_streffect; end
def map_ends;   Spriteset_Map.allocate.dispose_streffect; end

FORGET = $data_common_events[64].list   # what summoning Dorothy runs in battle
$game_switches[22] = true
$game_switches[1]  = true               # the first of the three characters you can start as

def play(summons)
  $game_temp = Game_Temp.new
  map_starts
  first = pick_up[0]
  map_ends
  summons.times { run_event(FORGET); map_starts; map_ends }
  map_starts
  [first] + pick_up
end

PickupFix.send(:remove_const, :ENABLED); PickupFix::ENABLED = false
first, y, got = play(1)
check "the game's bug: one summon moves the message up by #{first - y}", first - y == 40
first, y, got = play(12)
check "...and after twelve it's above the screen (y #{y}), though you get the item", y + 12 + 38 <= 0 && got == 1

PickupFix.send(:remove_const, :ENABLED); PickupFix::ENABLED = true
[1, 12, 30].each do |n|
  first, y, got = play(n)
  check "with the mod, after #{n} summons: where it should be, one item", y == first && got == 1
end
$game_temp = Game_Temp.new
40.times { $game_temp.getinfo_size << true }
map_starts
check "a game that already has the bug is put right", pick_up[0] == first
a = pick_up[0]
check "two at once still go above each other", a == first - 40
finish
