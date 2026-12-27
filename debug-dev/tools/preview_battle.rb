# Plays a fight and takes pictures of it, to see how the battle mods look
# without starting the game.
#
#   ruby tools/preview_battle.rb && python tools/preview.py battle   -> work\preview\battle_*.png
#   ruby tools/preview_battle.rb 41        a certain troop
#
# Needs the game's Graphics\System and Fonts folders, unpacked. Enemies whose
# picture isn't unpacked are grey shapes.
require_relative '../config'
TROOP = (ARGV[0] || 0).to_i
ARGV.replace([])
require_relative '../emu/harness'
require_relative '../emu/snapshot'
require_relative '../emu/talk'
require_relative '../emu/battle_kit'
require 'fileutils'
OUT = File.join(Cfg::ROOT, 'work', 'preview')
FileUtils.mkdir_p(OUT)
def shot(name)
  Fight.now.settle
  Snapshot.save(File.join(OUT, "battle_#{name}.json"))
  puts "battle_#{name}: #{Fight.now.shown.join(', ')}"
end

[GodMode, OneHitKill].each { |m| m.instance_variable_set(:@enabled, false) }
fresh(27)
srand 4
spells = $data_skills.compact.select { |s| s.stype_id == 2 && !s.name.empty? && !s.icon_index.zero? }
# Some of everything: attacks of different elements, healing, statuses.
hits  = spells.select { |s| DamagePreview.attack?(s) }
known = (hits.group_by { |s| s.damage.element_id }.values.map { |l| l.first(3) }.flatten + spells.select { |s| DamagePreview.heals?(s) }.first(6)).uniq.first(24)
# Without a troop: the first one with 3 enemies, one of them weak to something.
weak  = lambda { |t| t.members.size >= 3 && t.members.any? { |m| e = Game_Enemy.new(0, m.enemy_id); known.any? { |s| s.damage.element_id > 0 && e.element_rate(s.damage.element_id) > 1 } } }
troop = TROOP > 0 ? TROOP : $data_troops.compact.find(&weak).id
b = Fight.new(troop, party: [13, 17]) do |f|
  f.me.change_level(30, false)
  known.each { |s| f.me.learn_skill(s.id) }
  $game_party.gain_item($data_items[1], 5)
  $game_party.gain_item($data_items[3], 7)
end
$game_party.members.each { |m| m.instance_variable_set(:@hp, m.mhp * 2 / 3); m.instance_variable_set(:@mp, m.mmp) }
b.wait_for(b.me)
shot('1_command')
b.key(EnemyWeakness::OPEN_KEY)
shot('2_looking_at_enemies')
b.key(EnemyWeakness::OPEN_KEY) while b.window(:enemyweakness).visible
b.command(:attack)
shot('3_attack')
b.press(:B)
b.command('Sorcery')
shot('4_skill_list')
b.pick((hits & known).find { |s| s.need_selection? && EnemyWeakness.weak_count(b.me, s) > 0 }.name)
shot('5_skill_target')
b.press(:B)
if (all = known.find { |s| s.for_all? && DamagePreview.attack?(s) })
  b.active.select(b.active.instance_variable_get(:@data).index(all)); shot('6_skill_on_everyone')
end
b.press(:B)
b.command(:item)
b.pick($data_items[3].name)
shot('7_healing')
b.press(:B, :B)
b.foes.each_with_index { |e, i| [2, 3, 8, 26, 6, 29].first(2 + i * 2).each { |s| e.add_state(s) }; e.add_buff(2, 4); e.hp -= e.hp / (3 + i) }
shot('8_statuses')
