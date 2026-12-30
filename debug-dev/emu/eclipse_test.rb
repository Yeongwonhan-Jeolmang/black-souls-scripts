# The Eclipse: every part off and on, in the game's own fights and events, and
# played out in the real battle screen. Also that the game stays winnable.
require_relative '../config'
ARGV.replace([File.join(Cfg::ECLIPSE, 'TheEclipse.rb')]) if ARGV.empty?   # it isn't in the pack
require_relative 'harness'
require_relative 'talk'
require_relative 'battle_kit'
exit(0) unless has('TheEclipse')

E = TheEclipse
$set = { :ENABLED => true, :LEVEL => :total }
def E.opt(name); $set.key?(name) ? $set[name] : const_get(name); end
PARTS = [:TIMING, :POSTURE, :REGAIN, :HUNTERS, :KEEPSAKES, :STONES, :FEAST, :RAGE, :OFFERING, :MARK, :WORDS, :LOOK, :BLOOD, :MUSIC, :SUN, :ECLIPSED, :BOSSES, :NO_WAITING, :HEALING, :AILMENTS, :DARKNESS, :HUNT, :HOLLOWING, :SOULS, :SAVE_AT_BONFIRES]
def only(*parts); $set = { :ENABLED => true, :LEVEL => :total }; PARTS.each { |x| $set[x] = parts.include?(x) }; end
def off; $set[:ENABLED] = false; end
def near(a, b, by = 1); (a - b).abs <= by; end
def clean; E.keep(:@eclipse_wins, 0); E.keep(:@eclipse_deaths, 0); end
def line; EclipseBanner.instance_variable_get(:@text); end
def cmd(code, *params); it = Game_Interpreter.new; it.instance_variable_set(:@params, params); it.instance_variable_set(:@list, []); it.send("command_#{code}"); end
[:GodMode, :OneHitKill].each { |m| Object.const_get(m).instance_variable_set(:@enabled, false) if has(m.to_s) }
me = $game_party.members[0]
HOLLOW = 1
boss_id = lambda { |t| m = t.members.find { |x| E.boss?(Game_Enemy.new(0, x.enemy_id)) }; m && m.enemy_id }
bt   = $data_troops.compact.find { |t| t.members.size == 1 && boss_id.call(t) && $data_enemies[boss_id.call(t)].gold > 5000 }   # a fight with a boss
KING = boss_id.call(bt)

check "on from the start, whatever the Mod Menu has saved", E::ENABLED && !defined?(ModMenu::CHALLENGE)

puts "Enemies"
off; plain = (0..7).map { |i| Game_Enemy.new(0, HOLLOW).param(i) }; soul = Game_Enemy.new(0, HOLLOW).gold
only; hard = (0..7).map { |i| Game_Enemy.new(0, HOLLOW).param(i) }
check "more HP, attack, magic and speed", near(hard[0], plain[0] * 1.6) && near(hard[2], plain[2] * 1.3) && near(hard[4], plain[4] * 1.3) && near(hard[6], plain[6] * 1.2)
check "they start with all of it", Game_Enemy.new(0, HOLLOW).hp == hard[0]
$set[:LEVEL] = :partial; a = Game_Enemy.new(0, HOLLOW).mhp; $set[:LEVEL] = :black_sun; b = Game_Enemy.new(0, HOLLOW).mhp
check "three levels", a < hard[0] && b > hard[0]
only :SOULS; big = Game_Enemy.new(0, KING)
check "fewer souls", big.gold == ($data_enemies[KING].gold * 0.7).round
off; check "off: the game's own numbers", (0..7).map { |i| Game_Enemy.new(0, HOLLOW).param(i) } == plain && Game_Enemy.new(0, HOLLOW).gold == soul
bosses = $data_enemies.compact.select { |x| x.features.any? { |f| f.code == 63 && f.data_id == 1 } }
only; check "knows every boss (#{bosses.size})", bosses.all? { |x| E.boss?(Game_Enemy.new(0, x.id)) } && !E.boss?(Game_Enemy.new(0, HOLLOW))

puts "Eclipsed enemies"
only :ECLIPSED
old = E::LEVELS[:total][:eclipsed]; E::LEVELS[:total][:eclipsed] = 100
three = $data_troops.compact.find { |t| t.members.size >= 3 && t.members.map(&:enemy_id).uniq.size == 1 && t.members.none? { |m| E.boss?(Game_Enemy.new(0, m.enemy_id)) } }
$game_troop.setup(three.id); g = $game_troop.members
check "named, tougher and worth double", g.all? { |x| x.eclipsed? && x.name.start_with?("Eclipsed ") && x.hp == x.mhp } && near(g[0].mhp, $data_enemies[g[0].enemy_id].params[0] * 1.6 * 1.6) && g[0].gold == $data_enemies[g[0].enemy_id].gold * 2
check "still told apart by letters: #{g.map(&:name).inspect}", g.map(&:name).uniq.size == g.size
$game_troop.setup(bt.id); check "never a boss", $game_troop.members.select { |x| E.boss?(x) }.none?(&:eclipsed?)
E::LEVELS[:total][:eclipsed] = old
n = 0; 300.times { $game_troop.setup(three.id); n += $game_troop.members.count(&:eclipsed?) }
check "about 17 in 100 (#{n * 100 / (300 * g.size)})", (n * 100.0 / (300 * g.size)).between?(12, 22)
off; $game_troop.setup(three.id); check "off: none", $game_troop.members.none?(&:eclipsed?)

puts "The sun"
clean; only :SUN; $game_troop.setup(three.id); full = Game_Enemy.new(0, KING).mhp; g0 = Game_Enemy.new(0, KING).gold
1.upto(14) { BattleManager.battle_end(0) }
check "dark after 10 wins, and not more", E.step == 5 && E.wins == 14
check "a quarter more HP, half more souls", near(Game_Enemy.new(0, KING).mhp, full * 1.25, 2) && near(Game_Enemy.new(0, KING).gold, g0 * 1.5)
check "says so: #{line}", line == "The sun is gone"
clean; BattleManager.battle_end(1); check "running away doesn't bring it on", E.wins == 0

puts "Bonfires"
[1, 185, 189].each do |ce|
  only :SUN, :HEALING; E.keep(:@eclipse_wins, 10); $game_variables[1] = 7; $game_variables[2] = 4
  $data_common_events[ce].list.select { |c| c.code == 126 }.each { |c| cmd(126, *c.parameters) }
  check "event #{ce}: half the flasks, the sun returns", $game_party.item_number($data_items[1]) == 4 && $game_party.item_number($data_items[2]) == 2 && E.step == 0
end
only :SUN; $data_common_events[1].list.select { |c| c.code == 126 }.each { |c| cmd(126, *c.parameters) }
check "healing off: all of them", $game_party.item_number($data_items[1]) == 7
$game_party.lose_item($data_items[1], 99); only(*PARTS); cmd(126, 1, 0, 0, 1)
check "a flask you find is a whole flask", $game_party.item_number($data_items[1]) == 1

puts "Healing"
only :HEALING; me.recover_all; me.hp = 1; me.item_apply(me, $data_items[1])
check "a flask gives 37.5% instead of 50% (#{me.hp - 1} of #{me.mhp})", near(me.hp - 1, me.mhp * 0.375)
$game_party.on_battle_start; got = 8.times.map { me.hp = 1; me.item_apply(me, $data_items[1]); me.hp - 1 }
check "less each time in a fight, down to a point: #{got.inspect}", got[1] < got[0] && got[2] < got[1] && got[7] == got[6] && got[7] > 0
$game_party.on_battle_end; me.hp = 1; me.item_apply(me, $data_items[1]); check "back to normal after it", near(me.hp - 1, me.mhp * 0.375)
foe = Game_Enemy.new(0, KING); check "enemies heal as before", foe.rec == 1.0
off; me.hp = 1; me.item_apply(me, $data_items[1]); check "off: 50%", near(me.hp - 1, me.mhp * 0.5)

puts "Ailments"
off; me.recover_all; r0 = me.state_rate(3); only :AILMENTS
check "more often", near(me.state_rate(3), r0 * 1.25, 0.001) && (r = me.state_rate(14); off; me.state_rate(14) == r)
only :AILMENTS; t = Hash.new { |h, k| h[k] = [] }
200.times { [3, 6].each { |s| me.remove_state(s); me.result.clear; me.add_state(s); t[s] << me.instance_variable_get(:@state_turns)[s]; me.remove_state(s) } }
check "blind lasts #{t[3].min}-#{t[3].max} turns, sleep still #{t[6].min}-#{t[6].max}", t[3].minmax == [5, 8] && t[6].minmax == [3, 5]
f = Game_Enemy.new(0, HOLLOW); 50.times { f.result.clear; f.add_state(3); t[:foe] << f.instance_variable_get(:@state_turns)[3]; f.remove_state(3) }
check "not on enemies", t[:foe].max <= 5

puts "Dying and getting it back"
clean; only :HOLLOWING; me.recover_all; top = me.mhp
[11, 186, 188].each { |ce| E.died if $data_common_events[ce].list.any? { |c| c.parameters[0].to_s.include?("YOU DIED") } }
check "three deaths, 18% (#{me.mhp} of #{top})", near(me.mhp, top * 0.82)
5.times { E.died }; check "never more than 30%", near(me.mhp, top * 0.7)
play_event([RPG::EventCommand.new(117, 0, [32]), RPG::EventCommand.new], 1)
check "the game's own event for picking up souls gives it back", me.mhp == top && line == "Your strength returns"
E.died; $game_troop.setup(three.id); BattleManager.battle_end(0); check "not a normal win", me.mhp < top
$game_troop.setup(bt.id); BattleManager.battle_end(0); check "a boss does", me.mhp == top
r = isolated { clean; $game_party.gain_gold(500); play_event([RPG::EventCommand.new(117, 0, [11]), RPG::EventCommand.new], 1, 0, 3000) rescue nil; [E.deaths, $game_party.gold] }
check "counted once by the game's real death event: #{r.inspect}", r[0] == 1

puts "Souls"
clean; only :SOULS
shop = Window_ShopBuy.allocate; herb = $data_items[3]; shop.instance_variable_set(:@price, { herb => 50 })
check "prices", shop.price(herb) == 75 && (off; shop.price(herb) == 50)
only :SOULS; $game_party.lose_gold(9999999); $game_party.gain_gold(1000); $game_troop.setup(three.id); BattleManager.setup(three.id, true, true); BattleManager.save_bgm_and_bgs
class << BattleManager; alias eclipse_test_wait wait_for_message; def wait_for_message; end; end
BattleManager.instance_variable_set(:@preemptive, true); map_scene; ok = BattleManager.process_escape
class << BattleManager; alias wait_for_message eclipse_test_wait; end
check "running costs a tenth (#{$game_party.gold} left)", ok && $game_party.gold == 900
$game_message.clear

puts "On the map"
clean; only :HUNT
id, hunter = nil, nil
$game_map.setup(27); hunter = $game_map.events.values.find { |e| e.symbol_encount } || begin $game_map.events.values.each { |e| 5.times { e.update } }; $game_map.events.values.find { |e| e.symbol_encount } end
if hunter.nil?
  hunter = $game_map.events.values.first
end
hunter.enable_symbol_encount(0); off; d0 = hunter.reaction_distance; only :HUNT
check "notice you from #{hunter.reaction_distance} steps, not #{d0}", hunter.reaction_distance == d0 + 2
hunter.start_forming; s1 = hunter.move_speed; hunter.reaction_movement; s2 = hunter.move_speed; off; hunter.reaction_movement
check "run at speed #{s1}, not #{hunter.move_speed}", s1 == 4.5 && s2 == 4.5 && hunter.move_speed == 4
only :HUNT; hunter.enable_symbol_encount(2); check "ones that never chase still don't", hunter.reaction_distance == 0
only :SAVE_AT_BONFIRES; menu = Window_MenuCommand.allocate; $game_system.save_disabled = false
$game_map.setup(10); $game_player.moveto(10, 21); cold = menu.save_enabled
$game_self_switches[[10, 5, "A"]] = true; $game_map.refresh   # lit
fire = $game_map.events.values.find { |e| e.list && e.list.any? { |c| c.code == 117 && c.parameters[0] == 1 } }
$game_player.moveto(fire.x, fire.y + 1); a = menu.save_enabled; $game_player.moveto((fire.x + 12) % $game_map.width, fire.y); b = menu.save_enabled; off
check "saving only at a bonfire, if you want that", !cold && a && !b && menu.save_enabled
only :DARKNESS, :SUN; $game_player.moveto(10, 19); sky = EclipseSky.new; 60.times { sky.update }
dark, sun = sky.instance_variable_get(:@dark), sky.instance_variable_get(:@sun)
check "the dark is centred on you, under the mods' and the game's windows", dark.visible && dark.x == $game_player.screen_x && dark.z < 50 && sun.visible
E.keep(:@eclipse_wins, 10); sky.update; off; 60.times { sky.update }; check "off: gone", !dark.visible && !sun.visible
sky.dispose


puts "Words"
W = EclipseWords
clean; only :WORDS
said = Hash.new { |h, k| h[k] = [] }
Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].sort.each do |file|
  m = file[/\d+(?=\.)/].to_i
  load_data(file).events.each { |i, ev| ev.pages.each { |pg| pg.list.each_with_index { |c, n| said[pg.list[n + 1].parameters[0].rstrip] << ["#{m}:#{i}", c.parameters[0]] if c.code == 101 && pg.list[n + 1].code == 401 } } }
end
lost = W.rewritten.keys.reject { |k| k =~ /\A(\d+:\d+) (.*)/m ? said[$2].any? { |w, _| w == $1 } : said.key?(k) && said[k].any? }
check "all #{W.rewritten.size} rewritten lines are in the game#{lost.empty? ? '' : ': not ' + lost.inspect}", lost.empty?
faces = said.values.flatten(1).map { |_, f| f }.uniq
events = Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].map { |f| load_data(f).events.values.map { |e| e.pages.map { |q| q.list.select { |c| c.code == 108 }.map { |c| c.parameters[0].to_s[/NW名前指定 (.*)/, 1] } } } }.flatten.compact.uniq
check "everyone who talks (#{W.talk.size}) is in the game, with three lines each, twice", W.talk(1).keys == W.talk.keys && (W.talk.to_a + W.talk(1).to_a).all? { |k, l| (faces.include?(k) || events.include?(k)) && l.size == 3 }
W.boss_line(Game_Enemy.new(0, KING)); W.kit("")
names = $data_enemies.compact.map(&:name)
lines, kits = W.instance_variable_get(:@bosses), W.instance_variable_get(:@kits)
check "so are the bosses (#{lines.size} speak, #{kits.size} have gifts of their own)", (lines.keys + kits.keys).all? { |n| names.include?(n) }
left = $data_enemies.compact.select { |x| E.boss?(Game_Enemy.new(0, x.id)) }.map(&:name).uniq - kits.keys
check "the #{W::FACES.size} bosses with portraits are in the game, and so are the portraits", W::FACES.all? { |n, f| names.include?(n) && faces.include?(f) }
check "no boss is left out#{left.empty? ? '' : ': ' + left.inspect}", left.empty?
check "  every gift is one there is", kits.values.map { |k| k.drop(1) }.flatten.compact.uniq.all? { |g| W::TRAITS.key?(g) } && W::TRAITS.keys.all? { |g| kits.values.any? { |k| k.include?(g) } }
places = Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].map { |f| load_data(f).display_name }.uniq
W.place(""); mine = W.instance_variable_get(:@places)
check "so are the #{mine.size} places", mine.keys.all? { |n| places.include?(n) }
actors = $data_actors.compact.map(&:face_name)
check "and who talks at a bonfire (#{W.camps.size} scenes)", (W.camps.keys.map { |k| k.sub(/#.*/, "").split("+") }.flatten + W.camps.values.flatten(1).map(&:first).compact - ["-"]).all? { |f| actors.include?(f) }
W.news(""); check "and who has an opinion (#{W.instance_variable_get(:@news).size})", W.instance_variable_get(:@news).keys.all? { |k| w, n = k.split(" | "); (faces.include?(w) || events.include?(w)) && W::NEWS_WHEN.key?(n) && W.talk.key?(w) }
ruler = Bitmap.new(640, 40); ruler.font.size = Font.default_size
wide = lambda { |l| ruler.text_size(l.to_s.gsub(/\\C\[\d+\]/i, "").gsub('\\n[1]', "Grimmmmm").gsub(/\\V\[\d+\]/i, "999")).width }
boxes = W.instance_variable_get(:@bosses).map { |n, l| W.spoken(l[0]).map { |said, b| [b, said && W::FACES.key?(n)] } }.flatten(1) + W.rewritten.map { |k, l| [l, said[k.sub(/\A\d+:\d+ /, "")].any? { |_, f| !f.empty? }] } + (W.talk(0).to_a + W.talk(1).to_a + W.instance_variable_get(:@news).map { |k, l| [k.split(" | ")[0], l] }).map { |k, l| l.map { |b| [b, faces.include?(k)] } }.flatten(1) +
        (W.camps.values.flatten(1) + W.offered("").to_a + W.instance_variable_get(:@offered).values.flatten(1)).map { |f, l| [l, f != "-"] } +
        (W::TRAITS.values + [W::TEACH_WHITE, W::TEACH_RED, W::DOG_ASKS + W::DOG_ANSWERS] + W::DOG_AFTER.flatten(1) + EclipseHunters::ALL.keys.map { |h| W.hunter(h) + [W.hunter_near(h)] }.flatten(1) +
         W.stones.map { |x| ["Carved into the stone:"] + x } + W::INTRO + W::DREAMS + W::FEAST + W::OTHERS.map { |o| o.split("\n") }).map { |b| [b, false] }
bad = boxes.select { |l, face| l.size > 4 || l.any? { |x| wide[x] > (face ? 616 - 112 : 616) } }
check "all #{boxes.size} boxes fit#{bad.empty? ? '' : ':'}", bad.empty?
bad.each { |l, f| l.each { |x| puts "      #{wide[x]} of #{f ? 504 : 616}: #{x}" if wide[x] > (f ? 504 : 616) } }
long = W::ITEMS.values.map { |t| t.split("\n") }.flatten.select { |l| wide[l] > 616 }
check "so do the item texts#{long.empty? ? '' : ': not ' + long.inspect}", long.empty? && W::ITEMS.values.all? { |t| t.count("\n") <= 1 }

# Plays an event and keeps everything it says.
$heard = []
class Game_Message
  alias eclipse_test_add eclipse_add
  def eclipse_add(t); $heard << t; eclipse_test_add(t); end
end
hear = lambda { |list, id| $heard = []; play_event(list, id); $heard.uniq }
$game_map.setup(10); $game_map.events[3].refresh; hero = $game_map.events[3].event_page_list rescue nil
page = load_data(File.join(Cfg::DATA_COPY, 'Map010.rvdata2')).events[3].pages[0].list
own  = page.select { |c| c.code == 401 }.map { |c| c.parameters[0] }
check "the rewritten line is said: #{hear[page, 3].first}", $heard.first == "「Haha……another one with the Mark?」" && !$heard.include?(own[0])
off; check "off: the game's own", hear[page, 3].first == own[0]
box = lambda { |t, n| [RPG::EventCommand.new(101, 0, ["", 0, 0, 2])] + [RPG::EventCommand.new(401, 0, [t])] * n + [RPG::EventCommand.new] }
only :WORDS; check "lines nobody rewrote stay as they are", hear[box["Just this.", 2], 3] == ["Just this."]
big = said.keys.find { |k| k.include?("BONFIRE LIT") } || $data_common_events[11].list.map { |c| c.parameters[0].to_s }.find { |t| t.include?("YOU DIED") }
check "the big messages: #{W.big(big).delete('　')}", W.big(big) =~ /DARK DRAWS|FEAST TAKES/ && W.big("Hello").nil?

only :WORDS, :SUN; $game_system.instance_variable_set(:@eclipse_met, nil); E.keep(:@eclipse_falls, 0); E.keep(:@eclipse_offerings, 0)
cat = $game_map.events.values.find { |e| e.trigger == 0 && e.list } || $game_map.events.values.first
cat.instance_variable_set(:@trigger, 0)
talk = [RPG::EventCommand.new(101, 0, ["kata", 0, 0, 2]), RPG::EventCommand.new(401, 0, ["Hm."]), RPG::EventCommand.new]
first = hear[talk, cat.id]; again = hear[talk, cat.id]
E.keep(:@eclipse_wins, 10); dark = hear[talk, cat.id]; twice = hear[talk, cat.id]; E.rested; rest = hear[talk, cat.id]
check "nothing extra when you first meet, or twice in a row", first == ["Hm."] && again == ["Hm."] && twice == ["Hm."]
check "something new when the sun is gone, and after a rest", dark == W.talk["kata"][2] + ["Hm."] && rest == W.talk(1)["kata"][0] + ["Hm."]

W.apply; a = Vocab::Emerge.dup; off; W.apply; b = Vocab::Emerge.dup
check "battle texts: #{a.inspect}, and back to #{b.inspect}", a.include?("dark") && b == "%s appeared!"
check "  each takes the same values as the game's", W::BATTLE.all? { |k, t| t.scan("%s").size == Vocab.const_get(k).scan("%s").size }
i0 = $data_items[1].description; only :WORDS; check "item texts, and back", $data_items[1].description != i0 && (off; $data_items[1].description == i0)

only :WORDS, :SUN; E.keep(:@eclipse_wins, 10); E.keep(:@eclipse_dreams, 0)
fire = $data_common_events[1].list
d = 14.times.map { E.keep(:@eclipse_wins, 10); hear[fire.select { |c| c.code == 126 } + [RPG::EventCommand.new], 5] }
check "twelve dreams at bonfires, each once", d.first(11) == W::DREAMS.first(11) && d[11].first(3) == W::DREAMS[11] && d[12].empty? && d[13].empty?
check "the last one asks about the dog, and it's settled", d[11].include?(W::DOG_ASKS[0]) && E.kept(:@eclipse_beast) > 0; E.keep(:@eclipse_beast, 0)
E.keep(:@eclipse_wins, 2); E.keep(:@eclipse_dreams, 0); check "none with the sun up", hear[fire.select { |c| c.code == 126 } + [RPG::EventCommand.new], 5].empty?
E.keep(:@eclipse_intro, 0); map_scene; $game_map.interpreter.clear; $heard = []; E.intro; run_event
check "the story's start is told, once", $heard.first == "At noon, the sun went out." && ($heard = []; E.intro; !$game_map.interpreter.running?)

puts "The Feast"
clean; only :FEAST, :SUN, :WORDS; $game_map.setup(27); $game_map.interpreter.clear
E.instance_variable_set(:@troops_map, nil); ids = E.feast_troops
check "this map's own enemies (#{ids.size} fights), no bosses", ids.any? && ids.all? { |t| $data_troops[t].members.none? { |m| E.boss?(Game_Enemy.new(0, m.enemy_id)) } }
300.times { E.feast_step }; check "never while there's a sun", !$game_map.interpreter.running?
E.keep(:@eclipse_wins, 10); n = 0; n += 1 until (E.feast_step; $game_map.interpreter.running?) || n > 500
check "after #{n} steps they come", n.between?(20, 95)
started = nil
class << BattleManager; alias eclipse_test_setup setup; def setup(*a); $started = a; eclipse_test_setup(*a); end; end
$started = nil; map_scene; 400.times { $game_map.interpreter.update; $game_message.clear; break if $started }
check "it's a fight you can run from and lose: #{$started.inspect}", $started && ids.include?($started[0]) && $started[1] && $started[2]
$game_map.interpreter.clear
r = isolated { map_scene; $game_variables[29], $game_variables[30], $game_variables[31] = 11, 20, 10; $game_party.gain_gold(777); it = $game_map.interpreter; it.setup(E.feast_list(ids[0])); 200.times { it.update; $game_message.clear; break if BattleManager.instance_variable_get(:@event_proc) }
               BattleManager.instance_variable_get(:@event_proc).call(2); $heard = []; run_event; [$game_party.gold, $game_variables[19]] }
check "losing it is the game's own death: #{r.inspect}", r[0] == 0 && r[1] >= 777
$game_map.setup(10); check "none in the Holy Forest", E.feast_troops.empty?

puts "The Mark"
only; t0 = me.tgr; only :MARK; check "enemies pick you twice as often", me.tgr == t0 * 2
$game_map.setup(27); h = $game_map.events.values.find { |e| e.symbol_encount } || $game_map.events.values.first; h.enable_symbol_encount(0)
$game_map.events.values.each { |e| e.instance_variable_set(:@symbol_encount, false) unless e.equal?(h) }
$game_player.moveto(h.x, h.y + 1); near1 = E.danger; $game_player.moveto(h.x, h.y + 30); far1 = E.danger
check "burns when they're near (#{near1}), not when they're far (#{far1})", near1 == 1.0 && far1 == 0.0

puts "The look"
only :LOOK; tone = Tone.new(0, 0, 0, 0); clean; E.stain(tone, 80); $set[:SUN] = true; E.keep(:@eclipse_wins, 10); t2 = Tone.new(0, 0, 0, 0); E.stain(t2, 190)
check "redder and grayer as the sun goes", tone.red > 0 && t2.red > tone.red && t2.gray > tone.gray
w = Window_Base.new(0, 0, 100, 100); r = w.tone.red; off; w.update; check "windows, and back", r == 38 && w.tone.red != 38
$played = nil
class << Audio; alias eclipse_test_bgm eclipse_bgm_play; def eclipse_bgm_play(*a); $played = a; end; end
only :MUSIC, :SUN; Audio.bgm_play("x", 100, 100); low = $played[2]; clean; Audio.bgm_play("x", 100, 100, 7); mid = $played; off; Audio.bgm_play("x", 100, 100)
check "music at #{mid[2]}%, #{low}% without a sun, #{$played[2]}% when off", low < mid[2] && mid[2] < 100 && mid[3] == 7 && $played[2] == 100
only :LOOK, :DARKNESS, :MARK, :SUN; sky = EclipseSky.new; 300.times { sky.update }; ash = sky.instance_variable_get(:@ash)
check "ash falls", ash.count(&:visible) > 5 && ash.all? { |s| s.y <= Graphics.height + 2 }; sky.dispose

puts "In the battle screen"
isolated do
  clean; only :NO_WAITING; b = Fight.new(three.id); b.tough; b.wait_for(b.me)
  b.foes.each { |x| x.instance_variable_set(:@ap, 0) }; 400.times { b.hold([]) }
  ap = b.foes.map { |x| x.instance_variable_get(:@ap).to_i }
  check "gauges fill while you wait: #{ap.inspect}", ap.min > 200
  9000.times { b.hold([]) }; ap = b.foes.map { |x| x.instance_variable_get(:@ap).to_i }
  check "but stop short, and it's still your turn", ap.max == ATB::MAX_AP - 1 && b.actor == b.me && b.window(:actor_command).active
  b.command(:guard); check "your turn comes again", b.wait_for(b.me)
  off; b.foes.each { |x| x.instance_variable_set(:@ap, 0) }; 300.times { b.hold([]) }
  check "off: they wait", b.foes.all? { |x| x.instance_variable_get(:@ap) == 0 }
  $stdout.flush; $fail
end.tap { |x| $fail += x }
isolated do
  $fail = 0; clean; only :BOSSES; b = Fight.new(bt.id) { |f| f.me.define_singleton_method(:mhp) { 999_999 }; f.me.instance_variable_set(:@hp, 999_999) }
  king = b.foes.find { |x| E.boss?(x) }; b.wait_for(b.me); atk = king.atk
  king.add_state(3); king.instance_variable_set(:@hp, king.mhp / 2 - 1)
  b.command(:guard); b.wait_for(b.me)
  check "a boss at half HP: attack #{atk} to #{king.atk}, and no longer blind", king.eclipse_dawn? && king.atk > atk && !king.state?(3)
  check "only once", !king.eclipse_dawn_now?
  $stdout.flush; $fail
end.tap { |x| $fail += x }
isolated do
  $fail = 0; clean; only :RAGE, :BLOOD; E.rage = 0; b = Fight.new(three.id); b.tough; b.foes.each { |x| x.define_singleton_method(:atk) { 0 } }; b.wait_for(b.me)
  6.times { b.command(:attack); b.press(:C); b.wait_for(b.me); break if E.rage > 0 }; one = E.rage   # it can miss
  check "hitting fills it (#{one}%)", one.between?(3, 30)
  list = b.window(:actor_command).instance_variable_get(:@list).last
  check "the command shows it, and waits: #{list[:name].inspect}", [list[:name]].flatten[0].to_s.include?("%") && !list[:enabled]
  E.rage = 100; b.command(:guard); b.wait_for(b.me); a0, s0 = b.me.atk, b.me.agi; hp = b.me.hp; foes = b.foes.map(&:hp)
  peak = [0, 0]
  b.scene.define_singleton_method(:eclipse_rage_burns) { |who| peak = [b.me.atk, b.me.agi] if b.me.eclipse_raging?; super(who) }
  b.command(:eclipse_rage); b.wait_for(b.me)
  check "twice the attack and speed: #{a0}, #{s0} to #{peak[0]}, #{peak[1]}", peak[0] >= a0 * 2 - 2 && peak[1] >= s0 * 2 - 2
  check "every swing hits all of them", b.foes.map(&:hp).zip(foes).all? { |x, y| x < y }
  check "it burns HP, never the last (#{hp} to #{b.me.hp})", b.me.hp < hp && b.me.hp > 0
  check "it ends, empty, and leaves you slow", !b.me.eclipse_raging? && E.rage < 60 && b.me.debuff?(6)
  check "and it's your turn again", b.wait_for(b.me)
  E.rage = 100; b.me.instance_variable_set(:@hp, b.me.mhp / 5); b.command(:guard); 40.times { break if b.me.eclipse_raging?; b.settle }
  check "close to death it takes over by itself", b.me.eclipse_raging?
  $stdout.flush; $fail
end.tap { |x| $fail += x }
isolated do
  $fail = 0; clean; only :OFFERING, :HOLLOWING; b = Fight.new(three.id, party: [13, 17]) { |f| f.friends.each { |m| m.recover_all } }; b.wait_for(b.me)
  class Game_Message; alias eclipse_pick_add add; def add(t); eclipse_pick_add(t); $asked = t if t.to_s.include?("whispers"); end; end
  b.foes.each { |x| x.define_singleton_method(:atk) { 0 }; x.define_singleton_method(:mat) { 0 } }
  top = b.me.mhp; answer = 1
  b.choose = 1; b.command(:guard); b.me.add_state(1)
  pal = $game_party.members[1]; 80.times { break if pal.dead?; b.press(:C) }
  check "the Mark asks when you fall: #{$asked.inspect}", !$asked.nil?
  check "#{pal.name} for you: you're up with half your HP", pal.dead? && b.me.alive? && b.me.hp.between?(b.me.mhp * 4 / 10, b.me.mhp * 6 / 10)
  check "nothing brings #{pal.name} back in this fight", (pal.remove_state(1); pal.dead?)
  check "and it costs max HP (#{top} to #{b.me.mhp})", b.me.mhp < top
  $asked = nil; b.wait_for(b.me); b.command(:guard); b.me.add_state(1); 30.times { break if b.over?; b.press(:C) }
  check "only once a fight", $asked.nil?
  $game_party.on_battle_end; BattleManager.instance_variable_set(:@event_proc, nil); BattleManager.battle_end(1); pal.remove_state(1); check "after it, #{pal.name} can come back", pal.alive?
  $stdout.flush; $fail
end.tap { |x| $fail += x }
isolated do
  $fail = 0; clean; only(*PARTS); $set[:SAVE_AT_BONFIRES] = false; srand 7
  12.times do |k|
    b = Fight.new($data_troops.compact.select { |t| t.members.any? }[k * 9 + 3].id, party: [13]) { |f| f.me.change_level(40, false); f.friends.each { |m| m.recover_all } }
    60.times do
      ok = begin; b.wait_for(nil); rescue Fight::Stuck => e; ($slow ||= []) << [k, b.friends.map { |m| [m.name, m.hp, m.states.map(&:id), m.instance_variable_get(:@ap).to_i, m.eclipse_raging?, m.agi] }, b.foes.map { |m| [m.name, m.hp, m.instance_variable_get(:@ap).to_i] }, b.shown, $game_message.texts, e.message[0, 90]]; false; end
      break unless ok
      what = E.rage >= 100 && b.actor == b.me ? :eclipse_rage : [:attack, :guard][rand(2)]; b.command(what); b.press(:C) if what == :attack && !b.over?
    end
    BattleManager.instance_variable_set(:@phase, nil); $game_party.on_battle_end; $game_message.clear; $game_party.members.each { |m| m.eclipse_offered = nil; m.remove_state(1) }
  end
  check "a dozen whole fights with everything on#{': ' + $slow.inspect if $slow}", !$slow
  $stdout.flush; $fail
end.tap { |x| $fail += x }
finish
