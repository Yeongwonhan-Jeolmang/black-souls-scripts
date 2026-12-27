# Whole fights in the game's own battle screen, with real key presses: what
# the battle mods say has to come true, and nothing may cover what you need.
require_relative 'harness'
require_relative 'talk'
require_relative 'battle_kit'
[GodMode, OneHitKill].each { |m| m.instance_variable_set(:@enabled, false) }
def boxes(b); b.shown.map { |n| [n, b.window(n)] }; end
def over?(p, q); p.x < q.x + q.width && q.x < p.x + p.width && p.y < q.y + q.height && q.y < p.y + p.height; end
srand 11
spells = $data_skills.compact.select { |s| s.stype_id == 2 && !s.name.empty? && DamagePreview.attack?(s) && !s.damage.drain? && s.mp_cost <= 40 }
said = Hash.new(0); wrong = []; fights = 0; ended = 0; hits = []; covered = []
number = lambda { |t| t.delete(',').to_i }
$data_troops.compact.select { |t| t.members.size.between?(2, 4) && t.pages.all? { |p| p.list.size < 3 } }.sample(24, :random => Random.new(5)).each do |t|
  fresh(27)
  b = Fight.new(t.id, party: [13]) do |f|
    f.me.change_level(25, false)
    spells.each { |s| f.me.learn_skill(s.id) }
    $game_party.gain_item($data_items[3], 9)
  end
  b.me.define_singleton_method(:mmp) { 999 }
  $game_party.members.each { |m| m.define_singleton_method(:mhp) { 50_000 }; m.instance_variable_set(:@hp, 40_000) }
  fights += 1
  6.times do |turn|
    break unless b.wait_for(b.me)
    b.me.instance_variable_set(:@mp, 999); b.me.clear_states; next unless b.window(:actor_command).active
    # The menu can be read, whatever is open at the top.
    cmd = b.window(:actor_command)
    2.times { |n| boxes(b).each { |name, w| covered << [name, :command] if %w[turnorder_window enemyweakness_window damagepreview_window].include?(name) && over?(w, cmd) }; b.key(EnemyWeakness::OPEN_KEY) if n == 0 }
    b.key(EnemyWeakness::OPEN_KEY) while b.window(:enemyweakness).visible
    if turn == 4 && $game_party.members[1].alive?   # a herb for the companion
      b.command(:item); b.pick($data_items[3].name); b.aim(1); pal = $game_party.members[1]; was = pal.hp
      heal = number[b.text(:damagepreview)[/Heals ([\d,]+) HP/, 1].to_s]; pal.define_singleton_method(:hp=) { |v| @got = v - @hp if v > @hp; super(v) }
      b.press(:C); got = pal.instance_variable_get(:@got)
      wrong << [t.id, :herb, heal, got] unless got == heal; said[:herb] += 1
      next
    end
    turn.even? ? b.command(:attack) : (b.command('Sorcery'); b.pick(spells.select { |s| s.need_selection? }.sample.name))
    foe = b.foes.sample; b.aim(b.foes.index(foe))
    text = b.text(:damagepreview) or (wrong << [t.id, :no_box, b.shown]; break)
    unless b.shown.include?('skill_window')
      boxes(b).each { |name, w| covered << [name, :hp_bars] if w.y + w.height > 305 && w.y < 350 && !%w[status_window enemy_window actor_command_window log_window].include?(name) }
    end
    low, high = text[/([\d,]+)-([\d,]+) damage/] ? [$1, $2] : [text[/([\d,]+) damage/, 1]] * 2
    low, high = number[low.to_s], number[high.to_s]
    kills = text.include?('Kills it'); wont = text.include?("Won't kill it")
    hurt = []; hp = foe.hp; mine = true
    foe.define_singleton_method(:execute_damage) { |u| hurt << [u, @result.hp_damage, @result.critical]; super(u) }
    b.press(:C)
    foe.singleton_class.send(:remove_method, :execute_damage)
    me = hurt.select { |u, _, _| u == b.me }.first(1)[0]
    if me.nil? then said[:missed] += 1
    elsif foe.enemy.features.any? { |x| x.code == 64 } then nil
    else
      said[me[2] ? :critical : :hit] += 1
      wrong << [t.id, foe.name, text, me[1, 2]] unless me[2] ? me[1] >= low : me[1].between?(low, high)
      wrong << [t.id, foe.name, text, :lived] if kills && me[1] < hp
      wrong << [t.id, foe.name, text, :died] if wont && me[1] >= hp && !me[2]
    end
    foe.instance_variable_set(:@hp, foe.mhp) if foe.alive? && turn < 3 && !kills
  end
  ended += 1 if b.over?
end
check "#{fights} fights played (#{ended} to the end): #{said.inspect}", fights >= 20 && said[:hit] > 25 && said[:herb] > 3
check "what Damage Preview said came true#{': ' + wrong.first(4).inspect unless wrong.empty?}", wrong.empty?
check "nothing covers the commands or the enemies' HP bars#{': ' + covered.uniq.inspect unless covered.empty?}", covered.empty?

# How many enemy turns before mine, against who then really acts.
right = 0; off = []
$data_troops.compact.select { |t| t.members.size.between?(2, 3) && t.pages.all? { |p| p.list.size < 3 } }.sample(20, :random => Random.new(9)).each do |t|
  fresh(27); b = Fight.new(t.id, party: [13]).tough
  ($game_party.members + $game_troop.members).each { |m| def m.state_addable?(*); false; end; def m.add_buff(*); end; def m.add_debuff(*); end }
  3.times do
    break unless b.wait_for(b.me)
    n = b.text(:turnorder)[/(\d+|No) hits? before you/, 1]; n = n == 'No' ? 0 : n.to_i
    count = 0
    $game_troop.members.each { |e| e.define_singleton_method(:on_action_end) { count += 1; super() } }
    b.command(:guard); b.wait_for(b.me)
    count == n ? right += 1 : off << [t.id, n, count]
  end
end
check "'hits before you' was right #{right} times#{', wrong ' + off.size.to_s + ' times ' + off.first(3).inspect unless off.empty?}", off.empty? && right > 20

fresh(27); b = Fight.new(:two); b.me.instance_variable_set(:@hp, 1); b.foes.each { |e| e.instance_variable_set(:@hp, 1) }
b.wait_for(b.me); b.command(:attack); check "Esc goes back to the commands", (b.press(:B); b.window(:actor_command).active && !b.shown.include?('damagepreview_window'))
begin; b.command("Nothing"); rescue RuntimeError => e; check "the kit says what went wrong: #{e.message[0, 60]}...", e.message.include?("No command"); end
finish
