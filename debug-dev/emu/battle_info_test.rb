# Damage Preview against the game's own damage steps, and Turn Order against
# the game's own gauges.
require_relative 'harness'
require_relative 'real_keys'
require_relative 'talk'
def win(s, n); s.instance_variable_get(n); end
def texts(w); w.contents.ops.select { |o| o[0] == 'text' }.map { |o| o[5] }.join(' | '); end
class AnySpriteset; def method_missing(*a); nil; end; def respond_to?(*a); true; end; end
class << Graphics; def frame_rate; 60; end; end unless Graphics.respond_to?(:frame_rate) && Graphics.frame_rate
class Game_Battler   # the dice, when a test wants to choose how they fall
  attr_accessor :dice
  def rand(*a); n = a[0]; return Kernel.rand(*a) if @dice.nil? || !n.is_a?(Integer) || n <= 0; @dice == :low ? 0 : n - 1; end
end
D = DamagePreview
def fight(troop, gauge = nil)
  BattleManager.setup(troop, true, true); SceneManager.call(Scene_Battle); b = SceneManager.scene
  b.instance_variable_set(:@spriteset, AnySpriteset.new); b.create_all_windows
  ($game_party.members + $game_troop.members).each { |m| m.make_start_ap(0) }
  b
end
set(OneHitKill, false) rescue nil
OneHitKill.instance_variable_set(:@enabled, false)
three = $data_troops.compact.find { |t| t.members.size >= 3 }.id

puts "Damage Preview"
fresh(27); hero = $game_party.members[0]; b = fight(three); srand(5)
$game_variables[38] = 4
bad = []; n = 0
skills = ($data_skills + $data_items).compact.select { |s| !s.name.empty? && D.attack?(s) }
foes = $data_enemies.compact.reject { |e| e.name.empty? }
skills.each do |s|
  foes.sample(40, :random => Random.new(s.id)).each do |d|
    f = Game_Enemy.new(0, d.id)
    f.add_buff(3, 3) if rand(4) == 0
    f.add_state($data_states.compact.find { |x| x.features.any? { |y| y.code == 62 && y.data_id == 1 } }.id) if rand(5) == 0 rescue nil
    f.hp = [f.mhp - rand(f.mhp), 1].max
    p1 = D.numbers(hero, s, f)
    real = [:low, :high].map { |w| f.dice = w; f.result.clear; f.make_damage_value(hero, s); f.result.hp_damage }
    f.result.clear; f.result.critical = true; f.dice = :high; f.make_damage_value(hero, s); crit = f.result.hp_damage
    f.dice = nil
    mine = [p1.low, p1.high, p1.crit]
    n += 1
    bad << [s.name, d.name, mine, real, crit] unless mine.sort[0, 2] == real.sort && mine[2] == crit || mine[0, 2].sort == real.sort && mine[2] == crit
  end
end
check "same numbers as the game for #{n} attacks (#{skills.size} skills and items)#{bad.empty? ? '' : ': ' + bad.first(3).inspect}", bad.empty? && n > 3000
wrong = []; seen = Hash.new(0)
400.times do
  s = skills.sample; f = Game_Enemy.new(0, foes.sample.id)
  q = D.numbers(hero, s, f); next if q.high <= 0 || q.hits > 1
  f.hp = [[q.low * [0.5, 0.95, 1.05, 2].sample, 1].max.to_i, f.mhp].min
  q = D.numbers(hero, s, f); text, kind = D.verdict(q, f.hp); hp = f.hp; seen[kind] += 1
  dead = 40.times.count { f.result.clear; f.make_damage_value(hero, s); f.result.hp_damage >= hp }
  wrong << [s.name, text, dead] if (kind == :good && dead < 40) || (kind == :none && dead > 0)
end
check "'Kills it' always does, 'Won't kill it' never does (#{seen.inspect})#{wrong.first(2).inspect unless wrong.empty?}", wrong.empty? && seen.size == 3
f = Game_Enemy.new(0, foes[0].id); atk = $data_skills[hero.attack_skill_id]
hero.make_actions; hero.input.set_attack; hero.input.target_index = 0
check "a normal attack counts as often as the game does it", D.hits(hero, atk) == hero.input.targets_for_opponents.size * atk.repeats
multi = skills.find { |s| s.is_a?(RPG::Skill) && s.need_selection? && s.repeats == 3 }
q = D.numbers(hero, multi, f); check "three hits: #{D.amount(q)}", D.amount(q).start_with?("3 hits of") || q.high == 0
f.hp = 5; f.add_state(D::LAST_STAND); f.instance_variable_set(:@states, [59]); check "holding on: #{D.verdict(D.numbers(hero, atk, f), f.hp)[0]}", D.verdict(D.numbers(hero, atk, f), f.hp)[0].include?("1 HP")
f.instance_variable_set(:@states, [])
OneHitKill.instance_variable_set(:@enabled, true); f.hp = f.mhp
check "One-Hit Kill on: #{D.verdict(D.numbers(hero, atk, f), f.hp)[0]}", D.verdict(D.numbers(hero, atk, f), f.hp)[1] == :good
OneHitKill.instance_variable_set(:@enabled, false)

BattleManager.instance_variable_set(:@actor_index, 0)
box = win(b, :@damagepreview_window); target = win(b, :@enemy_window); skill = win(b, :@skill_window); items = win(b, :@item_window)
b.damagepreview_refresh; check "nothing while you choose a command", !box.visible
hero.input.set_attack; target.refresh; target.show; target.activate; target.select(0); b.damagepreview_refresh
check "aiming: #{texts(box)}", box.visible && texts(box) =~ /damage/ && box.y + box.height == target.y
$game_troop.alive_members[1].hp = 1; target.select(1); b.damagepreview_refresh
check "  the next enemy, with 1 HP: #{texts(box)}", texts(box).include?("Kills it")
heal = $data_skills.compact.find { |s| s.for_opponent? && s.damage.type == 0 && s.for_one? }; hero.input.set_skill(heal.id); b.damagepreview_refresh
check "  a skill without damage shows nothing", !box.visible
target.deactivate; target.hide
all = $data_skills.compact.select { |s| D.attack?(s) && s.for_all? && !s.for_random? }; rnd = $data_skills.compact.find { |s| D.attack?(s) && s.for_random? }
list = [all[0], rnd, heal]; skill.actor = hero; skill.instance_variable_set(:@data, list)
class << skill; def item; @data[index]; end; def item_max; 3; end; end
skill.show; skill.activate
[0, 1, 2].each { |i| skill.select(i); b.damagepreview_refresh
  check "  in the list, #{list[i].name}: #{box.visible ? texts(box) : 'nothing'}", i == 2 ? !box.visible : box.visible && texts(box) =~ (i == 0 ? /All enemies/ : /random/) }
skill.select(0); b.damagepreview_refresh; r = skill.cursor_rect
check "  it doesn't cover the cursor", box.y > skill.y + 12 + r.y + r.height
wide = []
skills.each { |s| [foes[3], foes[40], foes[-1]].each { |d| l = s.need_selection? ? D.one(hero, s, Game_Enemy.new(0, d.id)) : D.everyone(hero, s, [Game_Enemy.new(0, d.id)] * 4); next if l[0] =~ /\d,\d{3},\d{3}/; box.show_lines(l, 0); wide.concat(box.contents.ops.select { |o| o[0] == 'text' && o[5].strip.size > 0 && o[11] > o[3] * 1.05 }.map { |o| o[5] }) } }
check "every line fits#{': ' + wide.uniq.first(3).inspect unless wide.empty?}", wide.empty?
set(DamagePreview, false, :AREA); b.damagepreview_refresh; check "attacks on everyone can be switched off", !box.visible; set(DamagePreview, true, :AREA)
set(DamagePreview, false); b.damagepreview_refresh; check "off: nothing", !box.visible; set(DamagePreview, true)
skill.deactivate; skill.hide

puts "Turn Order"
# The game's own loop, from Scene_Battle#start_party_command_selection.
def really(b, n)
  order = []
  first = BattleManager.action_battler
  while order.size < n
    b.battlers_ap_cancel_reduce
    b.battlers_frame_update while BattleManager.make_action_orders == []
    b.battlers_ap_reduce
    order << (who = BattleManager.action_battler)
    who.ap = 0
  end
  order
end
def next_turn(b)
  b.battlers_ap_cancel_reduce
  b.battlers_frame_update while BattleManager.make_action_orders == []
  b.battlers_ap_reduce
  BattleManager.action_battler
end
off = []; rounds = 0
[[], [13], [13, 17], [21, 19, 28]].each do |friends|
  $data_troops.compact.select { |t| t.members.size > 0 }.sample(150, :random => Random.new(1)).each do |t|
    fresh(27); friends.each { |i| $game_party.add_actor(i) }
    b = fight(t.id)
    who = next_turn(b)
    BattleManager.instance_variable_set(:@actor_index, who.actor? ? who.index : -1)
    say = TurnOrder.forecast(10)
    did = really(b, 10)
    rounds += 1
    off << [t.id, say.map(&:name), did.map(&:name)] unless say.size == 10 && say.zip(did).all? { |x, y| x.equal?(y) }
  end
end
check "the next ten turns are right in #{rounds - off.size} of #{rounds} fights#{off.first(1).inspect unless off.empty?}", off.empty?

fresh(27); $game_party.add_actor(13); b = fight(three); next_turn(b)
BattleManager.instance_variable_set(:@actor_index, 0)
strip = win(b, :@turnorder_window); cmd = win(b, :@actor_command_window); weak = win(b, :@enemyweakness_window); target = win(b, :@enemy_window); help = win(b, :@help_window)
b.turnorder_refresh; check "nothing while things happen", !strip.visible
cmd.openness = 255; cmd.activate; b.turnorder_refresh
check "choosing: #{texts(strip)}", strip.visible && strip.y == 0 && texts(strip).start_with?($game_party.members[0].name)
before = texts(strip); aps = $game_troop.members.map(&:ap); b.turnorder_refresh; check "  looking doesn't move the gauges", aps == $game_troop.members.map(&:ap) && texts(strip) == before
$game_troop.members[0].add_state(7); b.turnorder_refresh
grey = strip.contents.ops.select { |o| o[0] == 'text' && o[5] == $game_troop.members[0].name }
check "  someone who can't move is still counted", !$game_troop.members[0].movable? && !grey.empty?
$game_troop.members[0].hp = 0; b.turnorder_refresh; check "  a dead one isn't", !texts(strip).include?($game_troop.members[0].name)
cmd.deactivate; target.refresh; target.show; target.activate; target.select(0); help.show
EnemyWeakness.clear_request; b.enemyweakness_refresh; b.turnorder_refresh
check "  aiming: under the weaknesses", strip.visible && weak.visible && strip.y == weak.y + weak.height
set(EnemyWeakness, false); b.enemyweakness_refresh; b.turnorder_refresh; check "  without those, under the help line", strip.y == help.y + help.height; set(EnemyWeakness, true)
wide = strip.contents.ops.select { |o| o[0] == 'text' && o[5].strip.size > 0 && (o[11] > o[3] * 1.05 || o[1] + o[3] > strip.contents.width) }
check "  names fit (#{strip.contents.ops.count { |o| o[0] == 'text' && o[5] != '→' }} turns shown)", wide.empty?
set(TurnOrder, false); b.turnorder_refresh; check "off: nothing", !strip.visible; set(TurnOrder, true)
finish
