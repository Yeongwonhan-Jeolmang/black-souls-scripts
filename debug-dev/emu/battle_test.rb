# God Mode and One-Hit Kill against the game's real enemies, skills and
# battle scripts.
require_relative '../config'
ARGV.replace(%w[GodMode OneHitKill].map { |m| Cfg.mod(m) }) if ARGV.empty?
require_relative 'harness'
# The stand-in engine doesn't work out damage formulas; the real one does.
class RPG::UsableItem::Damage
  def eval(a, b, v); [Kernel.eval(@formula), 0].max * sign rescue 0; end
end
$game_party.add_actor(13)   # Leaf, a summoned ally
hero = $game_party.members[0]
$game_party.instance_variable_set(:@in_battle, true)
$game_troop.setup(134)
foe = $game_troop.members[0]
skill = lambda { |id| $data_skills[id] }
fresh = lambda { hero.clear_states; hero.clear_buffs; hero.instance_variable_set(:@hp, hero.mhp); hero.instance_variable_set(:@mp, [hero.mmp, 1].max); hero.instance_variable_set(:@tp, 50) }
srand(1)

puts "== God Mode"
GodMode.instance_variable_set(:@enabled, false)
fresh.call; 20.times { hero.item_apply(foe, skill[1]) }
check "off: enemy attacks hurt", hero.hp < hero.mhp
fresh.call; 60.times { hero.item_apply(foe, skill[310]) }
check "off: the instant-death skill kills", hero.dead?
GodMode.instance_variable_set(:@enabled, true)
hero.instance_variable_set(:@hp, 1); hero.clear_states; fresh.call
used = $data_enemies.compact.map { |e| e.actions.map(&:skill_id) }.flatten.uniq.sort
hurt = []
used.each do |id|
  s = skill[id]; next unless s && [1, 2, 3, 4, 5, 6].include?(s.scope)   # aimed at us
  fresh.call; hp, mp, tp = hero.hp, hero.mp, hero.tp
  8.times { hero.item_apply(foe, s) }
  hurt << "#{id} #{s.name}" if hero.hp < hp || hero.mp < mp || hero.tp < tp || !hero.states.empty? || (0..7).any? { |i| hero.debuff?(i) } || hero.dead?
end
check "on: none of the enemies' attack skills do anything#{hurt.empty? ? '' : ": #{hurt.first(5).join(', ')}"}", hurt.empty?
fresh.call; GodMode::ALWAYS_BLOCK_STATES.each { |i| hero.add_state(i) }
check "on: harmful states from events are blocked", hero.states.empty?
fresh.call; hero.hp -= 50
check "on: HP can't be taken by events", hero.hp == hero.mhp
hero.instance_variable_set(:@hp, 1); hero.hp += 40
check "on: healing still works", hero.hp == 41
hero.add_state(27); hero.add_state(10)
check "on: helpful states still land", hero.state?(27) && hero.state?(10)
fresh.call; cost = $data_skills.compact.find { |s| s.mp_cost > 0 }
hero.instance_variable_set(:@mp, 999); hero.pay_skill_cost(cost)
check "on: your skills still cost MP", hero.mp < 999
GodMode.instance_variable_set(:@enabled, false)
fresh.call; hero.add_state(2); GodMode.set(true)
check "switching it on cures you", !hero.state?(2)
check "the summoned ally is protected too", GodMode.protects?($game_party.members.last)

puts "== One-Hit Kill"
OneHitKill.instance_variable_set(:@enabled, false)
foe.recover_all; foe.item_apply(hero, skill[1])
check "off: one attack doesn't kill", foe.alive?
OneHitKill.instance_variable_set(:@enabled, true)
left = []
$data_enemies.compact.each do |d|
  next if d.name.to_s.empty? || d.params[0] < 2
  e = Game_Enemy.new(0, d.id)
  e.add_state(16); e.add_state(18)                       # evading and parrying
  e.item_apply(hero, skill[1])
  left << "#{d.id} #{d.name}" if e.hp > 0 && !e.state?(27)
end
check "on: one attack takes any enemy to 0#{left.empty? ? '' : " (not: #{left.first(6).join(', ')})"}", left.empty?
foe.recover_all; foe.instance_variable_set(:@hp, 1); foe.item_apply(hero, $data_skills.compact.find { |s| s.damage.type == 3 && s.scope == 7 })
check "on: healing isn't turned into damage", foe.hp > 1

# Bosses that are kept standing at 0 HP until their phase change has run.
page_ok = lambda { |pg| $game_troop.conditions_met?(pg) }
[139, 156, 159, 180, 236, 257].each do |tid|
  $game_troop.setup(tid)
  boss = $game_troop.members[0]
  boss.add_state(10)
  boss.item_apply(hero, skill[1])
  standing = boss.hp == 0 && boss.alive?
  $game_switches[312] = $game_switches[305] = $game_switches[393] = true   # as after the earlier phases
  finale = $game_troop.troop.pages.select { |pg| pg.condition.enemy_valid && pg.condition.enemy_hp <= 1 && page_ok[pg] && pg.list.any? { |c| c.code == 333 && c.parameters[2] == 1 } }
  boss.remove_state(10); boss.add_state(boss.death_state_id)
  check "boss #{$data_troops[tid].name}: stands at 0 HP, its last phase still runs, then dies", standing && finale.size == 1 && boss.dead?
end
finish
