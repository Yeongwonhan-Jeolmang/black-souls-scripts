# The Eclipse's second half: the ring, posture, every gift, the hunters, the
# keepsakes, stones, scenes at bonfires and The Mark in the menu, with real keys.
require_relative '../config'
ARGV.replace([File.join(Cfg::ECLIPSE, 'TheEclipse.rb')]) if ARGV.empty?
require_relative 'harness'
require_relative 'talk'
require_relative 'battle_kit'
exit(0) unless has('TheEclipse')

E, W, K, H = TheEclipse, EclipseWords, EclipseKeepsakes, EclipseHunters
$set = {}
def E.opt(name); $set.key?(name) ? $set[name] : const_get(name); end
PARTS = W::RULES.keys - [:LEVEL]
def only(*parts); $set = { :ENABLED => true, :LEVEL => :total }; PARTS.each { |x| $set[x] = parts.include?(x) }; end
def var(k, v = nil); $game_system.instance_variable_set(k, v); end
def clean
  ($game_system.instance_variables.select { |v| v.to_s.start_with?("@eclipse") }).each { |v| var(v) }
  var(:@eclipse_taught, 3); var(:@eclipse_intro, 1)
end
def near(a, b, by = 1); (a - b).abs <= by; end
def section(name); puts name; end
# A test that hangs says where.
def play; isolated { Thread.new { sleep 300; $stderr.puts Thread.main.backtrace.first(20); exit!(1) }; $fail = 0; clean; yield; $stdout.flush; $fail }.tap { |x| $fail += x }; end
[:GodMode, :OneHitKill].each { |m| Object.const_get(m).instance_variable_set(:@enabled, false) if has(m.to_s) }
three = $data_troops.compact.find { |t| t.members.size >= 3 && t.members.map(&:enemy_id).uniq.size == 1 && t.members.none? { |m| E.boss?(Game_Enemy.new(0, m.enemy_id)) } }
bt    = $data_troops.compact.find { |t| t.members.size == 1 && (e = Game_Enemy.new(0, t.members[0].enemy_id); E.boss?(e)) && e.gold > 5000 }

# A key at a certain frame of the ring: $answer = [:C, 0] is Confirm, right on time.
$rings = []
class << EclipseDuel
  alias test_play play
  def play(scene, enemy, red); $rings << red; $ring = -1; test_play(scene, enemy, red); ensure $ring = nil; end
  def pace(enemy); [30, 0]; end
  def rand(n); n - 1; end              # no surprise reds
end
class << Graphics
  alias test_ring_update update
  def update
    test_ring_update
    return if !$ring || $game_message.visible
    $ring += 1
    $HELD = $answer && $ring == 30 + $answer[1] ? [$answer[0]] : []
  end
end
# One enemy attack on the hero, whatever the gauges say. Returns the HP it took.
def struck(b, foe, skill, answer, target = b.me)
  $answer = nil
  E::BAD.each { |i| b.me.remove_state(i) }
  b.wait_for(b.me)
  $answer = answer
  $rings.clear
  own = b.window(:actor_command)
  own.deactivate                       # in the game nobody acts while you choose
  hp, ap = target.hp, b.me.ap
  b.me.ap = $from || 0
  s = b.scene
  s.instance_variable_set(:@subject, foe)
  foe.use_item($data_skills[skill])
  s.show_animation(answer == :all ? b.friends : [target], 0)
  srand 5
  s.invoke_item(target, $data_skills[skill]) if target.alive?
  own.open                             # messages close it
  own.activate
  $ap, b.me.ap = b.me.ap, ap           # it's still your turn
  hp - target.hp
end
def even(foe); foe.define_singleton_method(:cri) { 0.0 }; foe.define_singleton_method(:hit) { 9.0 }; foe.define_singleton_method(:atk) { 200 }; foe.define_singleton_method(:mat) { 200 }; end
BLADE = 1
MAGIC = $data_skills.compact.find { |x| x.name == "Fire" && x.magical? && x.for_opponent? }.id

section "The ring"
play do
  only :TIMING, :POSTURE; b = Fight.new(bt.id) { |f| f.tough }; b.tough; foe = b.foes[0]; even(foe); [:eva, :grd, :cev, :mev].each { |m| b.me.define_singleton_method(m) { m == :grd ? 1.0 : 0.0 } }
  full = struck(b, foe, BLADE, nil)
  check "do nothing: the whole blow (#{full})", full > 0
  $rings.clear; good = struck(b, foe, BLADE, [:C, 5]); p1 = foe.eclipse_posture
  check "white, a little late: less than a third of it (#{good}), and posture (#{p1})", !$rings.last && near(good, full * 0.3, full * 0.06) && near(p1, 14)
  foe.eclipse_mend; best = struck(b, foe, BLADE, [:C, 0])
  check "right on time: nothing at all, more posture, and your gauge", best == 0 && near(foe.eclipse_posture, 22.5) && $ap >= ATB::MAX_AP / 4
  foe.eclipse_mend; bad = struck(b, foe, BLADE, [:C, -15]); wrong = struck(b, foe, BLADE, [:B, 0])
  check "too early or the wrong key: a fifth more (#{bad}, #{wrong})", bad > full * 1.1 && wrong > full * 1.1 && foe.eclipse_posture.to_f == 0
  $rings.clear; m = struck(b, foe, MAGIC, nil); d = struck(b, foe, MAGIC, [:B, 3]); c = struck(b, foe, MAGIC, [:C, 0])
  check "red: only dodging helps (#{m}, dodged #{d}, deflected #{c})", $rings.all? && m > 0 && d == 0 && c > m
  $set[:LEVEL] = :black_sun; e1 = struck(b, foe, BLADE, [:C, 5]); $set[:LEVEL] = :partial; e2 = struck(b, foe, BLADE, [:C, 7])
  check "less time under the black sun, more under a partial eclipse (#{e1}, #{e2} of #{full})", e1 == full && e2 < full * 0.4
  $set[:LEVEL] = :total
  poison = $data_skills.compact.find { |x| x.for_opponent? && x.physical? && x.for_one? && x.effects.none? { |f| f.code == 21 && f.data_id == 1 } && x.effects.any? { |f| f.code == 21 && f.data_id > 1 && f.value1 >= 1 } }
  if poison
    id = poison.effects.find { |f| f.code == 21 && f.data_id > 1 }.data_id
    b.me.define_singleton_method(:state_rate) { |s| 1.0 }; b.me.define_singleton_method(:state_resist?) { |s| false }
    struck(b, foe, poison.id, [:C, 0]); clear = !b.me.state?(id); 5.times { struck(b, foe, poison.id, nil) }
    check "#{poison.name}: no ailment if you deflect it", clear && b.me.state?(id); b.me.define_singleton_method(:state_rate) { |s| 0.0 }
  end
  $rings.clear; only :POSTURE; struck(b, foe, BLADE, [:C, 0]); check "off: no ring", $rings.empty?
  only :TIMING; var(:@eclipse_taught, 0); said = b.messages.size; struck(b, foe, BLADE, nil); struck(b, foe, MAGIC, nil); struck(b, foe, BLADE, nil); new = b.messages.drop(said).flatten
  check "each explained once, before the first", new.grep(/white ring/).size == 1 && new.grep(/red ring/i).size == 1
end
play do
  only :TIMING; b = Fight.new(three.id, party: [13]) { |f| f.tough }; b.tough; b.foes.each { |f| even(f); f.define_singleton_method(:agi) { 400 } }; $rings.clear
  $answer = nil; n = 0
  until $rings.size >= 6 || n > 40; b.wait_for(b.me); b.command(:guard); n += 1; end
  check "it comes with enemies' own turns (#{$rings.size} rings)", $rings.size >= 6
  $rings.clear; struck(b, b.foes[0], BLADE, [:C, 0], $game_party.members[1]); check "none when they strike someone else", $rings.empty?
  b.me.add_state(7); hp = b.me.hp; $rings.clear
  s = b.scene; s.instance_variable_set(:@subject, b.foes[0]); b.foes[0].use_item($data_skills[1]); s.show_animation([b.me], 0)
  check "none while you can't move", $rings.empty? || b.me.movable?
end

section "Posture and deathblows"
play do
  only :POSTURE; b = Fight.new(three.id) { |f| f.tough }; b.tough; foe = b.foes[0]; b.wait_for(b.me); b.me.define_singleton_method(:hit) { 9.0 }; b.me.define_singleton_method(:cri) { 0.0 }; foe.define_singleton_method(:cev) { 0.0 }; b.foes.each { |f| f.define_singleton_method(:eva) { 0.0 } }
  hits = 0; one = nil
  12.times { b.wait_for(b.me); hp = foe.hp; b.command(:attack); b.aim(0); b.press(:C); hits += 1; one ||= hp - foe.hp; break if foe.eclipse_broken? }
  check "a normal enemy breaks after #{hits} hits", hits.between?(6, 10) && foe.eclipse_broken?
  b.wait_for(b.me); hp = foe.hp; b.command(:attack); b.aim(0); b.press(:C); blow = hp - foe.hp
  check "then a deathblow: #{blow}, not #{one}", blow > one * 2.2 && !foe.eclipse_broken? && E.kept(:@eclipse_deathblows) == 1
  foe.eclipse_break; foe.ap = 0; 30.times { foe.ap_gain_point }; g = foe.ap_gain_point
  check "broken, its gauge stands still", g == 0
  200.times { foe.ap_gain_point }; check "but it finds its feet again", !foe.eclipse_broken? && foe.ap_gain_point > 0
  only; foe.eclipse_hurt_posture(500); check "off: nothing breaks", !foe.eclipse_broken?
end

section "Taking back HP"
play do
  only :REGAIN; b = Fight.new(three.id) { |f| f.tough }; b.tough; foe = b.foes[0]; even(foe); foe.define_singleton_method(:hit) { 9.0 }; b.me.define_singleton_method(:eva) { 0.0 }
  lost = struck(b, foe, BLADE, nil); r = b.me.eclipse_rally; hp = b.me.hp
  b.me.define_singleton_method(:hit) { 9.0 }; foe.define_singleton_method(:eva) { 0.0 }; b.scene.instance_variable_set(:@subject, b.me); b.scene.invoke_item(foe, $data_skills[1])
  check "half of #{lost} can be won back (#{r}), by hitting (#{b.me.hp - hp})", near(r, lost / 2) && b.me.hp > hp && b.me.hp - hp <= r
end

section "Bosses' gifts"
play do
  only :BOSSES, :POSTURE, :TIMING; b = Fight.new(bt.id, party: [13, 17]) { |f| f.tough }; b.tough; foe = b.foes[0]; even(foe); s = b.scene; me = b.me; b.wait_for(me)
  give = lambda { |*t| foe.instance_variable_set(:@eclipse_traits, t); foe.eclipse_count = 0; foe.eclipse_gaze = false; foe.eclipse_mend; foe.instance_variable_set(:@eclipse_shell_gone, false); foe.instance_variable_set(:@eclipse_dawn, true); foe.instance_variable_set(:@eclipse_last, true) }
  turn = lambda { s.eclipse_trait_turn(foe) }
  me.define_singleton_method(:hit) { 9.0 }; me.define_singleton_method(:cri) { 0.0 }; foe.define_singleton_method(:eva) { 0.0 }; me.define_singleton_method(:eva) { 0.0 }; me.define_singleton_method(:mev) { 0.0 }
  hit = lambda { srand 3; hp = foe.hp; foe.item_apply(me, $data_skills[1]); hp - foe.hp }
  give[]; plain = hit[]; foe.eclipse_mend
  give[:shell]; thick = hit[]; foe.eclipse_break; foe.eclipse_mend; after = hit[]
  check "shell: #{thick} of #{plain}, until it's broken once", near(thick, plain * 0.35, 3) && near(after, plain, 3)
  give[:thorns]; hp = me.hp; hit[]; check "thorns: it hurts you", me.hp < hp
  give[:dirge]; me.hp = me.mhp; 3.times { turn[] }; a = me.hp; turn[]; check "dirge: nothing for three turns, then 45%", a == me.mhp && near(me.hp, me.mhp * 0.55, 5)
  give[:dirge]; me.hp = me.mhp; 3.times { turn[] }; foe.eclipse_break; foe.eclipse_mend; turn[]; check "  breaking it starts the count anew", me.hp == me.mhp
  give[:ember]; me.hp = me.mhp; turn[]; check "ember: 4% a turn", near(me.hp, me.mhp * 0.96, 5)
  give[:gaze]; turn[]; a = foe.eclipse_gaze; turn[]; r = foe.eclipse_gaze; $rings.clear; me.hp = me.mhp; full = struck(b, foe, BLADE, nil); red = $rings.last; turn[]; me.hp = me.mhp; mild = struck(b, foe, BLADE, nil)
  check "gaze: every other turn a red one, #{full} and not #{mild}", !a && r && red && full > mild * 1.5
  give[:devour]; 3.times { turn[] }; held = foe.eclipse_held
  check "devour: swallows #{held && held.name}", held && held.hidden? && !held.equal?(me)
  foe.eclipse_break; check "  and lets go when it's broken", !held.hidden? && foe.eclipse_held.nil?
  give[:relentless]; foe.ap = 0; turn[]; check "relentless: half a gauge back at once", foe.ap >= ATB::MAX_AP * 0.45
  give[:rot]; r1 = me.rec; give[]; check "rot: healing halved", near(r1, me.rec / 2, 0.01)
  give[:feast]; foe.instance_variable_set(:@hp, 500_000); struck(b, foe, BLADE, nil); check "feast: it heals by what it takes", foe.hp > 500_000
  hp = foe.hp; struck(b, foe, BLADE, [:C, 0]); check "  not if you deflect it", foe.hp == hp
  give[:dread]; $from = 3000; struck(b, foe, BLADE, nil); a = $ap; struck(b, foe, BLADE, [:C, 4]); z = $ap; $from = nil; check "dread: empties your gauge, unless you answer", a == 0 && z >= 3000
  give[:frenzy]; me.hp = me.mhp; x = struck(b, foe, BLADE, nil); 5.times { turn[] }; y = struck(b, foe, BLADE, nil); check "frenzy: #{x} grows to #{y}", y > x * 1.25
  give[:veil]; a = foe.item_eva(me, $data_skills[1]); struck(b, foe, BLADE, [:C, 0]); v = foe.item_eva(me, $data_skills[1]); check "veil: half miss, until you answer", a >= 0.5 && v < 0.5
  give[:mirror]; EclipseDuel.clear; w0 = EclipseDuel.window(foe); 3.times { struck(b, foe, BLADE, [:C, 0]) }; w1 = EclipseDuel.window(foe); check "mirror: less time after each answer (#{w0}, #{w1})", w1 < w0
  foe.instance_variable_set(:@eclipse_last, false); foe.instance_variable_set(:@eclipse_rose, nil); foe.instance_variable_set(:@eclipse_traits, []); foe.define_singleton_method(:eclipse_kit) { ["x", nil, nil, :grave] }
  foe.instance_variable_set(:@hp, foe.mhp / 10); ok = foe.eclipse_last_now?; s.eclipse_last_stand(foe); check "grave: back up to a third, once", ok && near(foe.hp, foe.mhp * 0.35, 5) && !foe.eclipse_last_now?
  $set[:POSTURE] = false; give[:shell]; check "gifts that can't be beaten without a part that's off do nothing", !foe.eclipse_trait?(:shell)
end
play do
  only :BOSSES, :WORDS, :LOOK, :TIMING, :POSTURE; b = Fight.new(bt.id) { |f| f.tough }; foe = b.foes[0]; b.tough; b.wait_for(b.me); b.me.define_singleton_method(:hit) { 0.0 }
  foe.instance_variable_set(:@hp, foe.mhp / 2 - 1); b.command(:guard); b.wait_for(b.me); a = foe.eclipse_traits.to_a.dup
  foe.instance_variable_set(:@hp, foe.mhp / 5 - 1); b.command(:guard); b.wait_for(b.me); c = foe.eclipse_traits.to_a.dup
  check "#{foe.name}: #{a.inspect} at half HP, #{c.inspect} at a fifth", a == [W.kit(foe.enemy.name)[2]] && c == W.kit(foe.enemy.name).drop(2)
  said = b.messages.flatten; check "and says what each does", (W.trait(a[0]) + W.trait(c[1])).all? { |l| said.include?(l) } && W.boss_line(foe).all? { |l| said.include?(l) }
end
play do
  only(*PARTS); bad = []
  $data_troops.compact.select { |t| t.members.any? { |m| E.boss?(Game_Enemy.new(0, m.enemy_id)) } }.uniq { |t| t.members.map(&:enemy_id) }.each do |t|
    begin
      $answer = [[:C, 0], [:B, 0], nil][t.id % 3]
      b = Fight.new(t.id, party: [13]) { |f| f.me.change_level(60, false); f.friends.each { |m| m.recover_all } }
      6.times do
        break if b.over?
        b.wait_for(nil) or break
        b.foes.each { |f| f.instance_variable_set(:@hp, [f.hp * 45 / 100, 1].max) }
        what = [:attack, :guard][rand(2)]; b.command(what); b.press(:C) if what == :attack && !b.over?
      end
    rescue StandardError, Fight::Stuck => e
      bad << [t.id, t.name, e.class, e.message[0, 120], e.backtrace.to_a.first(2), b.friends.map { |m| [m.name, m.hp, m.ap, m.agi, m.hidden?, m.states.map(&:id)] }, b.foes.map { |m| [m.name, m.hp, m.ap, m.eclipse_traits] }, b.shown, BattleManager.instance_variable_get(:@phase), BattleManager.actor && BattleManager.actor.name]
    end
    BattleManager.instance_variable_set(:@phase, nil); $game_party.on_battle_end; $game_message.clear; $game_party.members.each { |m| m.appear; m.eclipse_offered = nil; m.remove_state(1) }
    clean
  end
  check "every boss fight in the game plays with everything on#{bad.empty? ? '' : ': not ' + bad.first(6).inspect + " (#{bad.size})"}", bad.empty?
end

section "Who's speaking"
play do
  only :BOSSES, :WORDS, :HUNTERS
  $game_system.use_name_window = true          # the game's opening does this
  class Window_Base; alias test_name show_name; def show_name(f, i); n = test_name(f, i); ($seen ||= []) << [f, n]; n; end; end
  meet = lambda { |name, setup| t = $data_troops.compact.find { |x| x.members.any? { |m| $data_enemies[m.enemy_id].name == name } }
    H.call_one(setup) if setup
    b = Fight.new(t.id) { |f| f.tough }; b.tough; b.wait_for(b.me); foe = b.foes.find { |x| setup || x.enemy.name == name }; $seen = [] unless setup; b.scene.eclipse_dawn(foe) unless setup
    BattleManager.instance_variable_set(:@phase, nil); $seen }
  check "a boss with a portrait shows it, and its name", meet["La Belle", nil].include?(["beru", "La Belle"])
  check "one without shows its name", meet["King Sinbad", nil].include?(["", "King Sinbad"])
  parts = W.spoken(W.instance_variable_get(:@bosses)["Red Hood"][0]); check "what's told isn't said", parts.map(&:first) == [true, false]
  $seen = []; check "a hunter too", meet["Hollow", :knight].include?(["", "Sir Nobody"])
end

section "Hunters"
play do
  only :HUNTERS, :BOSSES, :WORDS, :KEEPSAKES
  srand 1; check "four, and the last one only when they're dead", H.around.size == 4 && !H.around.include?(:guest)
  H::ALL.each { |id, h| check "#{h[:name]}: a picture of the game's (#{H.picture(id)}), all its lines", h[:picture].include?(H.picture(id)) && W.hunter(id).size == 7 && W.hunter_near(id).any? }
  hp = nil
  meet = lambda { |id| H.call_one(id); b = Fight.new(three.id) { |f| f.tough }; b }
  b = meet[:knight]; k = b.foes[0]
  normal = $data_troops[three.id].members.map { |m| $data_enemies[m.enemy_id].params[0] }.max * 1.35
  check "comes alone, #{k.name}, #{k.mhp} HP", b.foes.size == 1 && k.name == "Sir Nobody" && near(k.mhp, normal * 5, 20) && E.boss?(k) && k.index == 0
  check "and greets you", b.messages.flatten.include?(W.hunter(:knight)[0][0])
  b.wait_for(b.me); k.instance_variable_set(:@hp, k.mhp * 55 / 100); b.command(:guard); 60.times { break if b.over?; b.settle }
  check "leaves with 60% or less: over, and remembered", b.over? && b.messages.flatten.include?(W.hunter(:knight)[3][0]) && near(H.log[:knight][1], 0.55, 0.02) && !H.dead?(:knight)
  BattleManager.instance_variable_set(:@phase, nil)
  b = meet[:knight]; k = b.foes[0]; check "comes back as wounded (#{(k.hp_rate * 100).round}%)", near(k.hp_rate, 0.55, 0.02) && b.messages.flatten.include?(W.hunter(:knight)[1][0])
  b.wait_for(b.me); k.instance_variable_set(:@hp, k.mhp * 20 / 100); b.command(:guard); 60.times { break if b.over?; b.settle }; BattleManager.instance_variable_set(:@phase, nil)
  b = meet[:knight]; k = b.foes[0]; b.wait_for(b.me); k.instance_variable_set(:@hp, 1); check "the third time it stays", H.leaves_at(:knight) == 0
  k.add_state(1); k.instance_variable_set(:@hp, 0); b.command(:guard); 80.times { break if b.over?; b.settle }
  BattleManager.battle_end(0) unless H.dead?(:knight)
  check "dead for good, and you keep its #{W.keepsake(:gorget)[0]}", H.dead?(:knight) && K.owned.include?(:gorget) && !H.around.include?(:knight)
  told = E.instance_variable_get(:@told); check "with its last words", told.to_a.include?(W.hunter(:knight)[6])
  H::ALL.keys.first(4).each { |id| H.entry(id)[2] = true }; check "then the last one comes", H.around == [:guest] && H.leaves_at(:guest) == 0
  $game_troop.setup(three.id); check "nobody else is replaced", $game_troop.members.size == three.members.size && $game_troop.members.none?(&:eclipse_hunter)
end
play do
  only :HUNTERS, :FEAST, :SUN, :WORDS; $game_map.setup(27); E.instance_variable_set(:@troops_map, nil); E.keep(:@eclipse_wins, 10); seen = 0
  400.times { $game_map.interpreter.clear; E.instance_variable_set(:@feast_left, 1); E.feast_step; seen += 1 if H.coming; H.instance_variable_set(:@next, nil) }
  check "#{seen * 100 / 400} in 100 attacks at the Feast", (seen / 4.0).between?(20, 40)
end

section "Keepsakes"
play do
  only :KEEPSAKES; me = E.hero; me.recover_all; base = (0..7).map { |i| me.param(i) }; rec = me.rec
  check "none to begin with", K.owned.empty?
  E.count(:@eclipse_bosses); check "the first boss gives you one, and you wear it", K.owned == [:splinter] && K.worn?(:splinter)
  earned = { :thumb => [:@eclipse_deathblows, 20], :eyelid => [:@eclipse_answers, 60], :match => [:@eclipse_feasts, 5], :thread => [:@eclipse_camps, 5], :feather => [:@eclipse_stones, 5], :nail => [:@eclipse_stones, 15], :coin => [:@eclipse_stones, 28] }
  check "the others for what you do", earned.all? { |id, (key, n)| (n - 1 - E.kept(key)).times { E.count(key) }; no = K.owned.include?(id); E.count(key); !no && K.owned.include?(id) }
  check "you wear only two", K.worn.size == 2 && K.ids.size == 13 && K.ids.all? { |i| W.keepsake(i).size == 3 && W.deed(i) }
  $game_map.setup(10); $game_player.moveto(10, 21); check "changed only near a bonfire", K.toggle(:splinter) == :far
  $game_self_switches[[10, 5, "A"]] = true; $game_map.refresh
  fire = $game_map.events.values.find { |e| e.list && e.list.any? { |c| c.code == 117 && c.parameters[0] == 1 } }; $game_player.moveto(fire.x, fire.y + 1)
  check "take off, put on, not a third", K.toggle(:thumb) == :off && K.toggle(:feather) == :on && K.toggle(:nail) == :full
  wear = lambda { |*i| var(:@eclipse_worn, i); me.refresh }
  wear[:feather]; a = me.mhp; wear[:eyelid]; d = me.def; wear[:nail]; h = me.rec; wear[:gorget]; g = me.rec; wear[]
  check "each has its price", near(a, base[0] * 0.9) && near(d, base[3] * 0.9) && near(h, rec * 0.7, 0.01) && near(g, rec * 0.75, 0.01)
  wear[:thread]; $game_party.add_actor(13); check "red thread: stronger with company (#{base[2]}, #{me.atk})", near(me.atk, base[2] * 1.06); $game_party.remove_actor(13)
  only :KEEPSAKES, :SUN; wear[:match]; E.keep(:@eclipse_wins, 10); a = E.step; E.keep(:@eclipse_wins, 14); z = E.step; wear[]; check "unlit match: four fights longer", a == 4 && z == 5
  wear[:coin]; only :KEEPSAKES, :HOLLOWING; E.died; check "dead man's coin: a death counts twice", E.deaths == 2
  wear[:collar]; E.rage = 0; E.rage += 10; check "collar: rage by half again (#{E.rage})", E.rage == 15
  only; wear[:feather]; check "off: they do nothing", me.mhp == base[0]
end
play do
  only :KEEPSAKES, :TIMING; K.give(:gorget); b = Fight.new(bt.id) { |f| f.me.define_singleton_method(:mhp) { 9_999_999 }; f.me.instance_variable_set(:@hp, 9_999_999) }; foe = b.foes[0]; even(foe); foe.define_singleton_method(:atk) { 9_999_999 }; b.me.define_singleton_method(:eva) { 0.0 }; b.me.hp = b.me.mhp
  struck(b, foe, BLADE, nil); one = b.me.hp; b.me.hp = 50; $game_party.members[0]; struck(b, foe, BLADE, nil)
  check "gorget: one killing blow leaves 1 HP, the next doesn't", one == 1 && b.me.dead?
end

section "The dog"
play do
  only :RAGE; me = E.hero; E.keep(:@eclipse_beast, 1); check "chained: short, free, never by itself", E.beast[:turns] == 3 && E.beast[:burn] == 0 && E.beast[:wakes] == 0
  b = Fight.new(three.id) { |f| f.tough }; b.tough; b.foes.each { |f| f.define_singleton_method(:atk) { 0 } }; b.wait_for(b.me); E.rage = 100; hp = b.me.hp; b.command(:eclipse_rage); b.wait_for(b.me)
  check "  played: no HP lost, not slow after it", b.me.hp >= hp - 50 && !b.me.eclipse_raging? && !b.me.debuff?(6)
  E.keep(:@eclipse_beast, 2); E.rage = 100; a = b.me.atk; b.me.eclipse_take_over; check "loose: #{a} to #{b.me.atk}", b.me.atk > a * 2.6
end

section "At a bonfire"
play do
  only :WORDS, :SUN
  fire = $data_common_events[1].list.select { |c| c.code == 126 } + [RPG::EventCommand.new]
  $told = []
  class Game_Message; alias test_add eclipse_add; def eclipse_add(t); $told << t; test_add(t); end; end
  rest = lambda { |wins| E.keep(:@eclipse_wins, wins); $told = []; play_event(fire, 5); $told.dup }
  check "alone: quiet", rest[2].empty?
  $game_party.add_actor(13); one = rest[2]; two = rest[2]; three3 = rest[2]
  check "with Leaf: two scenes, each once", one.size > 2 && two.size > 2 && one != two && three3.empty?
  $game_party.add_actor(20); check "two who know each other talk to each other first", rest[2].any? { |l| l.include?("borrow my wings") }
  E.keep(:@eclipse_gave, 13); check "who you offered has something to say", rest[2].any? { |l| l.include?("a leaf in a river") } && E.kept(:@eclipse_gave) == 0
  check "no fight won, no scene", rest[0].empty?
  check "counted", E.kept(:@eclipse_camps) == 3
end

section "Carved stones"
play do
  only :STONES; made, bad, ids = 0, [], []
  Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].sort.each do |f|
    id = f[/\d+(?=\.)/].to_i
    $game_map.setup(id); next if $game_map.display_name.empty?
    spot = (0...$game_map.width).to_a.product((0...$game_map.height).to_a).select { |x, y| [2, 4, 6, 8].count { |d| $game_map.passable?(x, y, d) } == 4 }
    next if spot.empty?
    $game_player.moveto(*spot[spot.size / 2]); t = Time.now; EclipseStones.place; took = Time.now - t; ids << took
    s = EclipseStones.here or next
    made += 1
    bad << id unless $game_map.events_xy(s[0], s[1]).empty? && [2, 4, 6, 8].any? { |d| $game_map.passable?(s[0], s[1], d) }
  end
  check "#{made} stones, all where you can stand#{bad.empty? ? '' : ': not ' + bad.inspect}", made >= 28 && bad.empty?
  check "found quickly (#{(ids.max * 1000).round} ms at most, here)", ids.max < 0.5
  check "each says something else (#{W.stones.size} texts)", (n = EclipseStones.placed.values.compact.map { |s| s[2] }).uniq.size == n.size && n.max < W.stones.size
  id, s = EclipseStones.placed.find { |_, v| v }
  $game_map.setup(id); $game_player.moveto(s[0], s[1]); map_scene; $game_map.interpreter.clear; $game_message.clear; gold = $game_party.gold
  ok = $game_player.check_action_event; check "Confirm on it: read, with Souls under it (#{$game_party.gold - gold})", ok && $game_map.interpreter.running? && $game_party.gold > gold && s[3]
  $game_map.interpreter.clear; gold = $game_party.gold; $game_player.check_action_event; check "only once, but you can read it again", $game_party.gold == gold && $game_map.interpreter.running?
  $game_map.interpreter.clear; $game_player.moveto(s[0], s[1] + 1); check "not from next to it", !EclipseStones.on_it?
end

section "The Mark"
play do
  def E.opt(name); own = $game_system.instance_variable_get(:@eclipse_options); own && own.key?(name) ? own[name] : const_get(name); end
  list = Window_MenuCommand.allocate.tap { |w| w.instance_variable_set(:@list, []); w.make_command_list }.instance_variable_get(:@list)
  check "in the main menu", list.any? { |c| c[:symbol] == :eclipse_mark }
  K.give(:splinter); H.entry(:nun)[0] = 1; H.entry(:nun)[1] = 0.6
  SceneManager.instance_variable_set(:@background_bitmap, Bitmap.new(640, 480)); s = Scene_EclipseMark.new; SceneManager.instance_variable_set(:@scene, s); s.start
  body, pages, foot = %w[@body @pages @foot].map { |v| s.instance_variable_get(v) }
  tap = lambda { |k| $HELD = [k]; s.update; $HELD = []; s.update }
  shown = lambda { |w| w.contents.ops.select { |o| o[0] == 'text' }.map { |o| o[5] }.join(' ') }
  16.times { s.update }
  check "keepsakes, with what you still have to do", shown[body].include?("Splinter of the Slab worn") && shown[body].include?("of 20")
  tap[:RIGHT]; check "the hunt", body.page == :hunt && shown[body].include?("The Candle Nun 60% left") && shown[body].include?("Something out there")
  tap[:RIGHT]; tap[:C]; check "rules", body.page == :rules && body.active && shown[body].include?("Total eclipse")
  tap[:C]; check "  the level: #{E.opt(:LEVEL)}", E.opt(:LEVEL) == :black_sun
  tap[:DOWN]; tap[:C]; check "  a part off, and back on", !E.on?(:TIMING) && (tap[:C]; E.on?(:TIMING))
  check "  every setting is there", W::RULES.keys.sort == (E.constants.map(&:to_sym) & W::RULES.keys).sort && (E.constants.map(&:to_sym).select { |c| [true, false].include?(E.const_get(c)) } - [:ENABLED]).all? { |c| W::RULES.key?(c) }
  tap[:B]; tap[:RIGHT]; tap[:C]; check "a guide", body.page == :guide && W::GUIDE.all? { |g| g.size.between?(2, 4) }
  wide = (W::RULES.map { |k, t| k == :LEVEL ? t : t.drop(1) } + W::GUIDE.map { |g| g.drop(1) } + W::KEEPSAKES.values.map { |k| k.drop(1) } + W::DEEDS.values.map { |x| [x] } + W::PAGES.values.map { |x| x.split("\n") }).flatten.select { |l| foot.contents.font.size = 19; foot.contents.text_size(l).width > 608 }
  check "every text fits#{wide.empty? ? '' : ': not ' + wide.inspect}", wide.empty?
  tap[:B]; tap[:B]; check "and back out", SceneManager.scene != s || !pages.active
  s.terminate rescue nil
end
finish
