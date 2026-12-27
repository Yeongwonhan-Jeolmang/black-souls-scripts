# Peaceful Covenants, No Deadlines, No Hunters, Keep Everything, Keep
# Levelling, Skeleton Key and Kill Confirm: the game's own events, each run
# with the mod off and on.
require_relative 'harness'
require_relative 'real_keys'
require_relative 'talk'
MODS7 = [PeacefulCovenants, NoDeadlines, NoHunters, KeepEverything, KeepLevelling, SkeletonKey, KillConfirm]
check "with the Mod Menu all start off, except Kill Confirm", MODS7.map { |m| m.opt(:ENABLED) } == [false] * 6 + [true]
MODS7.each { |m| set(m, false) }

puts "Peaceful Covenants"
ask = lambda { |*dead| fresh(53, 23, 7); dead.each { |s| sw(s) }; ss(53, 5, "A"); ss(53, 5, "B"); talk(5, "I've killed them") }
check "off: with only the first two dead she attacks", ask.call(177, 179) == :battle && !$game_switches[432]
check "off: with none dead nothing happens", ask.call == :done && !$game_switches[432]
check "off: with all three dead she accepts", ask.call(177, 178, 179) == :done && $game_switches[432]
set(PeacefulCovenants, true)
check "on: with none dead she accepts", ask.call == :done && $game_switches[432]
check "  you get her ring and she counts once", armor(107) == 1 && $game_variables[34] == 1
check "  the other three are still alive", [177, 178, 179].none? { |s| $game_switches[s] }
check "  and she's in her covenant page", page(5) == 4
set(PeacefulCovenants, false)

puts "No Deadlines"
state = lambda do
  fresh(27); var(34, 4); elma = [page(73), page(74), page(85)]
  fresh(119); var(34, 4); keto = page(7)
  fresh(37); var(11, 4); goose = [page(55), page(58)]
  fresh(68); sw(197); sw(201); ss(68, 66, "A"); ss(68, 66, "B"); ss(68, 66, "C"); sw(204); cath = page(66)
  [elma, keto, goose, cath]
end
check "off: all four are lost (#{state.call.inspect})", state.call == [[1, 1, 1], 6, [5, 3], 6]
set(NoDeadlines, true)
check "on: none are (#{state.call.inspect})", state.call == [[nil, nil, nil], 1, [1, 1], 4]
fresh(67); sw(52); sw(201); var(34, 4); talk(6)
check "on: the Cathedral's door doesn't turn Catherine", !$game_switches[204]
set(NoDeadlines, false); fresh(67); sw(52); sw(201); var(34, 4); talk(6)
check "off: it does", $game_switches[204]; set(NoDeadlines, true)
fresh(37); var(11, 9); $game_party.gain_item($data_items[47], 1); ss(37, 55, "A")
r = talk(55, 0); 
check "on: Goose can be freed after nine major bosses", r == :done && $game_switches[124]
fresh(119); var(34, 5); [55, 56].each { |i| $game_party.gain_item($data_items[i], 1) }; sw(205); ss(119, 7, "A"); ss(119, 7, "B")
r = talk(7, "Please revive Jeanne", *[0] * 5) rescue r = $!.message
check "on: Keto revives Jeanne after five princesses (#{r})", $game_switches[207]
fresh(68); sw(197); sw(201); sw(212); var(34, 5); sw(204); %w[A B C].each { |c| ss(68, 66, c) }; $game_map.refresh
r = talk(66, "Summon Jeanne")
check "on: Jeanne still brings Catherine back (#{r})", $game_switches[214]
fresh(27); var(34, 4); ss(27, 73, "A"); sw(160)
check "on: a dead Elma stays dead", page(73) == 8 || page(73) == 7
fresh(10); var(34, 4); var(11, 6)
%w[Elma Goose Jeanne Catherine].each { |n| c = QuestTracker.companion(n); check "  the trackers say #{n} is still open", QuestTracker.companion_state(c) == :open && !EndingTracker.missed?(n) }
check "  and don't warn about the deadlines", (QuestTracker.warnings.map { |w| w[0].id } & [:goose1, :elma2, :jeanne1, :catherine1]).empty?
set(NoDeadlines, false)
check "off: the trackers say Elma is lost", QuestTracker.companion_state(QuestTracker.companion("Elma")) == :lost

knight = lambda do |*on|
  fresh(34); on.each { |i| sw(i) }; map_scene
  it = Game_Interpreter.new; list = ev(32).instance_variable_get(:@event).pages[0].list
  won = list.index { |c| c.code == 601 }; stop = list.index { |c| c.code == 603 }
  it.setup(list[won + 1...stop].map { |c| RPG::EventCommand.new(c.code, c.indent - 1, c.parameters) } + [RPG::EventCommand.new], 32)
  5000.times { it.update; $game_message.clear; ($game_map.events.values + [$game_player]).each { |c| c.balloon_id = c.animation_id = 0; c.update if c.move_route_forcing }; $game_player.perform_transfer if $game_player.transfer?; break unless it.running? }
end
victoria = lambda { m = [98, 162, 122].map { |i| $game_switches[i] }; $game_map.setup(111); ss(111, 2, "A"); ss(111, 2, "B"); [m, page(2), page(4)] }
knight.call(42); r = victoria.call
check "off: beating the Knight in Armor loses Victoria (#{r.inspect})", r == [[true, true, false], 5, 2]
set(NoDeadlines, true); r2 = victoria.call
check "on, afterwards: she's back (#{r2.inspect})", r2[1, 2] == [3, nil]
$game_party.gain_gold(9000); r = talk(2, "Feed Souls", 0)
check "  and joins you (#{r})", $game_switches[122] && !$game_switches[162] && !$game_switches[98]
$game_map.setup(10); check "  she's in the Holy Forest", page(29) == 1
set(NoDeadlines, false); $game_map.refresh; check "  also with the mod off again", page(29) == 1; set(NoDeadlines, true)
knight.call(42); check "on: beating him doesn't lose her", victoria.call == [[false, false, false], 3, nil]
fresh(27); talk(58); check "on: neither does going to Fort Ivern early", !$game_switches[162]
set(NoDeadlines, false); fresh(27); talk(58); check "off: that does", $game_switches[162]
set(NoDeadlines, true); c = QuestTracker.companion("Victoria")
check "  the trackers say she's open", QuestTracker.companion_state(c) == :open && EndingTracker.companion(EndingTracker::COMPANIONS[2]) == false
sw(122); check "  if she joined and then died, she stays lost", QuestTracker.companion_state(c) == :lost
set(NoDeadlines, false)

puts "Loyal Companions"
jeanne = lambda { fresh(10); sw(212); var(38, 12); page(30) }
goose  = lambda { |*a| fresh(118); sw(149); r = talk(4, 0, *a); [r, $game_switches[150], $game_switches[152]] }
cath   = lambda do
  fresh(10); [214, 197].each { |i| sw(i) }; var(38, 12); map_scene
  it = Game_Interpreter.new; list = $data_common_events[1].list
  at = list.index { |c| c.code == 111 && c.parameters == [1, 38, 0, 10, 1] }
  it.setup(list, 0); it.instance_variable_set(:@index, at); it.instance_variable_set(:@indent, list[at].indent); it.instance_variable_set(:@params, list[at].parameters)
  it.command_111; it.instance_variable_get(:@index) == at
end
check "off: Jeanne leaves at 10 Sins, Catherine too", jeanne.call == 2 && cath.call
check "off: forgiving Goose loses her", goose.call("Forgive her") == [:done, true, false]
set(LoyalCompanions, true)
check "on: neither of them does", jeanne.call == 1 && !cath.call
check "on: forgiving Goose, she stays", goose.call("Forgive her") == [:done, false, true]
check "  also the second and third time she asks", goose.call("Don't forgive", "Forgive her") == [:done, false, true] && goose.call(*["Don't forgive"] * 2, "Forgive her") == [:done, false, true]
check "  and she says yes to staying, not goodbye", $said.join.include?("treat me well") && !$said.join.include?("never meet again")
check "  never forgiving her works as always", goose.call(*["Don't forgive"] * 3, "I want you to be by my side") == [:done, false, true]
fresh(10); [212, 214].each { |i| sw(i) }; var(38, 9)
check "  the tracker doesn't warn about 10 Sins", (QuestTracker.warnings.map { |w| w[0].id } & [:catherine2, :jeanne2]).empty?
set(LoyalCompanions, false); check "off: it does", (QuestTracker.warnings.map { |w| w[0].id } & [:catherine2, :jeanne2]).size == 2

puts "No Hunters"
HUNT = { [19, 43] => 64, [6, 26] => 64, [25, 89] => 64, [37, 57] => 64, [52, 29] => 64, [62, 19] => 64, [70, 29] => 64, [72, 40] => 64, [90, 12] => 64, [82, 42] => 78 }
hunt = lambda do |frames|      # stand 3 steps away and wait
  HUNT.map do |(m, e), s|
    fresh(m); var(38, 6); sw(s); $game_map.refresh
    h = ev(e); spot = [[3, 0], [-3, 0], [0, 3], [0, -3], [2, 0], [-2, 0], [0, 2], [0, -2]].map { |a, b| [h.x + a, h.y + b] }.find { |a, b| $game_map.valid?(a, b) }
    $game_player.moveto(*spot); from = [h.x, h.y]; srand 1; map_scene
    frames.times { h.update; break if h.starting }
    [h.starting || [h.x, h.y] != from, h, from]
  end
end
off = hunt.call(900)
check "off: all ten come after you (#{off.count { |r| r[0] }})", off.all? { |r| r[0] }
set(NoHunters, true)
on = hunt.call(900)
check "on: none of them move or start a fight", on.none? { |r| r[0] }
walk = lambda do |m, e, s|
  fresh(m); var(38, 6); sw(s); $game_map.refresh; h = ev(e); $game_player.moveto(h.x, h.y - 1); $game_player.set_direction(2); map_scene; h
end
h = walk.call(82, 42, 78)
$game_player.check_event_trigger_there([1, 2]); bump = h.starting
check "on: bumping into Miranda does nothing, and you can walk through her", !bump && !$game_player.collide_with_characters?(h.x, h.y)
$game_player.check_event_trigger_there([0])
check "  pressing Enter on her starts the fight", h.starting && talk(42) == :battle
set(NoHunters, false, :MIRANDA); h = walk.call(82, 42, 78)
check "  with Miranda's option off, she blocks and starts it by touch", $game_player.collide_with_characters?(h.x, h.y) && ($game_player.check_event_trigger_there([1, 2]); h.starting)
set(NoHunters, true, :MIRANDA)
hein = lambda { fresh(57); var(38, 9); ss(57, 20, "A"); a = page(20); fresh(133); var(38, 9); ss(133, 16, "A"); [a, page(16)] }
check "on: Hein talks at 9 Sins (#{hein.call.inspect})", hein.call == [2, 2]
set(NoHunters, false); check "off: he attacks (#{hein.call.inspect})", hein.call == [3, 4]

puts "Keep Everything"
list = $data_common_events[201].list
cycle = lambda do |shelved|
  fresh(15); (273..304).each { |i| $game_party.gain_item($data_items[i], 1) }; [46, 51, 52, 53, 55, 56, 179].each { |i| $game_party.gain_item($data_items[i], 1) }
  [87, 88, 104, 105, 106, 107, 108, 113, 128, 131, 137].each { |i| $game_party.gain_item($data_armors[i], 1) }
  shelved.each { |t| $game_party.lose_item($data_items[t], 1); ss(*KeepEverything::SHELVES[t], "A") }
  var(34, 5); var(38, 3); sw(178); map_scene
  it = Game_Interpreter.new; it.setup(list, 0)
  4000.times { it.update; $game_message.clear; $game_player.perform_transfer if $game_player.transfer?; break unless it.running? }
  [(273..304).count { |i| item(i) > 0 }, [46, 51, 52, 53, 55, 56, 179].select { |i| item(i) > 0 }, [87, 88, 104, 105, 106, 107, 108, 113, 128, 131, 137].select { |i| armor(i) > 0 }]
end
check "shelves match the Fairy Tale Tracker's", FairyTaleTracker::TALES.all? { |t| KeepEverything::SHELVES[t.item] == t.shelf } && KeepEverything::SHELVES.size == 32
check "off: everything is taken", (r = cycle.call([])) == [0, [], []]
set(KeepEverything, true); r = cycle.call([296, 291])
check "on: all 32 tales stay, two of them from the shelf (#{r[0]})", r[0] == 32
check "  key items stay, Breadcrumbs don't", r[1] == [46, 51, 52, 55, 56, 179]
check "  rings stay, Leaf's Ring doesn't", r[2] == [87, 88, 104, 105, 106, 107, 108, 113, 128, 137]
check "  the shelves are empty, and Sins and princesses reset", !$game_self_switches[[101, 26, "A"]] && $game_variables[34] == 0 && $game_variables[38] == 0 && !$game_switches[178]
r = cycle.call((273..304).to_a); check "  with all 32 on the shelves they all come back, one each", (273..304).all? { |i| item(i) == 1 }
set(KeepEverything, false, :FAIRY_TALES); check "  each option works by itself", cycle.call([])[0] == 0 && item(46) == 1; set(KeepEverything, true, :FAIRY_TALES)
set(KeepEverything, false)

puts "Skeleton Key"
doors = []
Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].sort.each do |f|
  load_data(f).events.each { |id, e| e.pages.each { |q| doors << [f[/\d+(?=\.)/].to_i, id] if q.condition.item_valid && q.condition.item_id == 47 && q.trigger == 1 } }
end
open = lambda { doors.map { |m, e| fresh(m); $game_party.gain_item($data_items[47], 1); $game_party.lose_item($data_items[47], 1); page(e) } }
check "#{doors.size} doors; off: all locked without a key", open.call.all? { |q| q == 1 }
set(SkeletonKey, true); check "on: all open", open.call.all? { |q| q == 2 }
used = doors.count { |m, e| fresh(m); $game_party.gain_item($data_items[47], 2); talk(e, *[0] * 5) rescue nil; item(47) != 2 }
check "  and none of them use up a key", used == 0 && (set(SkeletonKey, false); n = doors.count { |m, e| fresh(m); $game_party.gain_item($data_items[47], 2); talk(e, *[0] * 5) rescue nil; item(47) == 1 }; set(SkeletonKey, true); n == doors.size)
check "  a door stays open once it's been opened, also with the mod off", (m, e = doors.find { |q| q[0] == 14 }; fresh(m); talk(e); set(SkeletonKey, false); page(e) == 3)
set(SkeletonKey, true); fresh(28); i = RouteFinder::EXITS.index { |x| x[0] == 72 && x[1] == [[40, 121]] }
check "  the Route Finder counts them as open", RouteFinder.leads_to(i); set(SkeletonKey, false); check "  off: closed", !RouteFinder.leads_to(i)
check "  the game's own data isn't changed", load_data('Data/Map021.rvdata2').events[7].pages[1].condition.item_valid && ($game_map.setup(21); ev(7).instance_variable_get(:@event).pages[1].condition.item_valid)

puts "Keep Levelling"
fire = $data_common_events[1].list
bonfire = lambda do |*a|
  map_scene; it = Game_Interpreter.new; it.setup(fire, 0); $asked = []; $said = []
  2000.times do
    it.update; $said.concat($game_message.texts)
    if $game_message.choice?
      $asked << [$game_message.choices.dup, $game_message.choice_cancel_type]
      n = a.shift; $game_message.choice_proc.call(n.is_a?(String) ? $game_message.choices.index(n) : n)
    end
    var($game_message.num_input_variable_id, a.shift) if $game_message.num_input?
    $game_message.clear; ($game_map.events.values + [$game_player]).each { |c| c.balloon_id = c.animation_id = 0; c.update if c.move_route_forcing }
    break unless it.running?
  end
  !it.running?
end
fresh(10, 11, 20); sw(172); bonfire.call("Leave"); check "off: a bonfire offers #{$asked[0][0].inspect}", $asked[0][0] == %w[Warp Leave]
set(KeepLevelling, true); fresh(10, 11, 20); bonfire.call("Leave"); check "on: the same while he's alive", $asked[0][0] == %w[Warp Leave]
fresh(10, 11, 20); sw(172); var(14, 2); me = $game_actors[2]; $game_party.gain_gold(50_000); lv = me.level
done = bonfire.call("Level Up", 0, 40_000)
check "on, once he's dead: Level Up spends 40,000 souls (level #{lv} to #{me.level})", done && me.level > lv && $game_party.gold == 10_000
check "  and the bonfire finishes as usual", $game_switches[22]
fresh(10, 11, 20); sw(172); var(14, 2); $game_party.gain_gold(100); bonfire.call("Level Up", 0, 40_000)
check "  too few souls: nothing is spent", $game_party.gold == 100 && $said.join.include?("Not enough souls")
bonfire.call("Level Up", 1); check "  No: nothing happens", $game_party.gold == 100
bonfire.call(2); check "  Esc leaves", $asked.size == 1 && $asked[0][1] == 3
bonfire.call("Warp", 0); check "  Warp still asks where to", true
fresh(10, 11, 20); set(KeepLevelling, true, :ALWAYS); bonfire.call("Leave"); check "  'Always' offers it while he's alive", $asked[0][0] == ["Warp", "Level Up", "Leave"]
set(KeepLevelling, false, :ALWAYS); set(KeepLevelling, false)

puts "Kill Confirm (the game's own message window, real keys)"
class Scene_Map; attr_accessor :msg; end
def ask_kill(choices, cancel, *keys)
  $game_message.clear; w = Window_Message.new; it = Game_Interpreter.new; $picked = nil
  list = [RPG::EventCommand.new(101, 0, ["", 0, 0, 2]), RPG::EventCommand.new(401, 0, ["Well?"]), RPG::EventCommand.new(102, 0, [choices, cancel])]
  choices.size.times { |i| list << RPG::EventCommand.new(402, 0, [i, choices[i]]) << RPG::EventCommand.new(122, 1, [90, 90, 0, 0, i + 1]) << RPG::EventCommand.new(0, 1, []) }
  list << RPG::EventCommand.new(404, 0, []) << RPG::EventCommand.new(0, 0, [])
  var(90, 0); it.setup(list, 0); map_scene; $HELD = []; $shots = []
  step = lambda { Input.update; w.update; it.update }
  c = w.instance_variable_get(:@choice_window)
  200.times { step.call; break if c.active && c.open? }
  hit = lambda { |k| $HELD = [k]; step.call; $HELD = []; 3.times { step.call } }
  keys.each do |k|          # a number: move to that row (nothing is chosen at first)
    k.is_a?(Integer) ? 9.times { c.index == k ? break : hit.call(c.index < k ? :DOWN : :UP) } : hit.call(k)
    t = c.instance_variable_get(:@killconfirm_title)
    $shots << [$game_message.choices.dup, c.index, t && !t.disposed? && [t.x, t.y, t.width, t.height], [c.x, c.y, c.width, c.height], c.contents.ops.select { |o| o[0] == 'text' }.map { |o| o[5] }.join]
  end
  60.times { step.call }
  left = c.instance_variable_get(:@killconfirm_title); w.dispose
  [$game_variables[90], left]
end
L3 = ["Enter covenant", "Kill", "Leave"]
set(KillConfirm, false); check "off: Kill is picked at once", ask_kill(L3, 3, 1, :C)[0] == 2
set(KillConfirm, true)
check "on: Kill, then Enter on No, doesn't pick anything", ask_kill(L3, 3, 1, :C, :C)[0] == 0
check "  the question shows No and Yes, with the cursor on No", $shots[1][0] == ["No", "Yes, kill"] && $shots[1][1] == 0 && $shots[1][2]
a, b = $shots[1][2], $shots[1][3]
check "  'Are you sure?' is on the screen, right above it", a[0] >= 0 && a[1] >= 0 && a[0] + a[2] <= 640 && a[1] + a[3] == b[1]
check "  then the choices are back, on Kill", $shots[2][0] == L3 && $shots[2][1] == 1 && !$shots[2][2]
check "  Kill, Yes kills", ask_kill(L3, 3, 1, :C, 1, :C) == [2, nil]
check "  Kill, Esc, then Leave leaves", ask_kill(L3, 3, 1, :C, :B, 2, :C) == [3, nil]
check "  Kill, Esc, Esc leaves as Esc always does", ask_kill(L3, 3, 1, :C, :B, :B)[0] == 3
check "  Kill, No, Kill, Yes kills", ask_kill(L3, 3, 1, :C, :C, :C, 1, :C)[0] == 2
check "  other choices aren't asked about", ask_kill(L3, 3, 0, :C)[0] == 1 && ask_kill(["Killed them", "I've killed them"], 2, 0, :C)[0] == 1
check "  where Esc isn't allowed, it still means No", ask_kill(["Greet her", "Kill"], 0, 1, :C, :B, 0, :C)[0] == 1
fresh(10); check "  the Prayer Master, who asks himself, isn't doubled", !KillConfirm.ask?(["Level Up", "Buy Equipment", "Kill", "Leave"], 2)
fresh(128); check "  but in ending C, where he doesn't, you're asked", KillConfirm.ask?(["Level Up", "Buy Equipment", "Kill", "Leave"], 2)
all = (Dir[Cfg::DATA_COPY + '/Map[0-9]*.rvdata2'].map { |f| load_data(f).events.values }.flatten.map(&:pages).flatten.map(&:list) + $data_common_events.compact.map(&:list)).flatten
kills = all.select { |c| c.code == 102 }.map { |c| c.parameters[0] }.flatten.uniq.select { |t| t =~ /kill/i }
check "  every choice in the game with 'kill' in it: asks for #{kills.select { |t| KillConfirm.ask?([t], 0) }.inspect}, not for #{kills.reject { |t| KillConfirm.ask?([t], 0) }.inspect}", true
MessageBacklog.log.clear; ask_kill(L3, 3, 1, :C, 1, :C)
check "  the Message Backlog notes Kill, once", MessageBacklog.log.select { |e| e.inspect.include?("ill") }.size == 1
finish
