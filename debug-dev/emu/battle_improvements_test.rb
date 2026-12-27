# Healing in Damage Preview, the count in Turn Order, "Weak" in the skill
# list and the turns on status icons, against the game's own battle scripts.
require_relative 'harness'
require_relative 'real_keys'
require_relative 'talk'
def win(s, n); s.instance_variable_get(n); end
def texts(w); w.contents.ops.select { |o| o[0] == 'text' }.map { |o| o[5] }.join(' | '); end
class AnySpriteset; def method_missing(*a); nil; end; def respond_to?(*a); true; end; end
class Game_Battler   # the dice, when a test wants to choose how they fall
  attr_accessor :dice
  def rand(*a); n = a[0]; return Kernel.rand(*a) if @dice.nil?; return 0.999 if n.nil?; @dice == :low ? 0 : n - 1; end
end
D = DamagePreview
def fight(troop)
  BattleManager.setup(troop, true, true); SceneManager.call(Scene_Battle); b = SceneManager.scene
  b.instance_variable_set(:@spriteset, AnySpriteset.new); b.create_all_windows
  ($game_party.members + $game_troop.members).each { |m| m.make_start_ap(0) }
  b
end
def next_turn(b)
  b.battlers_ap_cancel_reduce
  b.battlers_frame_update while BattleManager.make_action_orders == []
  b.battlers_ap_reduce
  BattleManager.action_battler
end
[GodMode, OneHitKill].each { |m| m.instance_variable_set(:@enabled, false) }
three = $data_troops.compact.find { |t| t.members.size >= 3 }.id

puts "Damage Preview: healing"
fresh(27); [13, 17].each { |i| $game_party.add_actor(i) }; b = fight(three); $game_party.instance_variable_set(:@in_battle, true)
user, pal, = $game_party.members
heals = ($data_skills + $data_items).compact.select { |s| !s.name.empty? && D.heals?(s) && !s.for_user? }
check "every healing skill and item (#{heals.size})", heals.size >= 20
bad = []; n = 0; srand 6
$bonus = 1.0; def pal.rec; $bonus; end   # like a ring that makes healing stronger
heals.each do |s|
  12.times do |k|
    $bonus = [1.0, 1.5, 0.5][k % 3]
    pal.clear_states; pal.add_state(55) if k % 4 == 3 && !s.for_dead_friend?
    pal.instance_variable_set(:@mp, rand(pal.mmp + 1))
    s.for_dead_friend? ? pal.add_state(1) : pal.instance_variable_set(:@hp, 1 + rand(pal.mhp))
    hp, mp = pal.hp, pal.mp
    guess = D.healing(user, s, pal)
    real = [:low, :high].map do |w|
      pal.clear_states; pal.add_state(55) if k % 4 == 3 && !s.for_dead_friend?
      pal.instance_variable_set(:@mp, mp); pal.instance_variable_set(:@hp, hp)
      pal.add_state(1) if s.for_dead_friend?
      pal.dice = w; user.dice = w; pal.item_apply(user, s); pal.dice = user.dice = nil
      [pal.hp - hp, pal.mp - mp]
    end
    n += 1
    mine = [guess[0], guess[1]].map { |v| [v, pal.mhp - hp].min }
    want = real.map(&:first).sort
    bad << [s.name, k, guess, mine, real, hp, pal.mhp] unless mine == want && [guess[2], pal.mmp - mp].min == real[0][1]
  end
end
pal.clear_states; $bonus = 1.0
check "same as the game for #{n} tries#{bad.empty? ? '' : ": #{bad.size} " + bad.first(4).inspect}", bad.empty?
heal = $data_skills[26]; herb = $data_items[3]
pal.instance_variable_set(:@hp, pal.mhp - 100); l = D.heal_one(user, herb, pal); need = 100
check "with 100 HP missing: #{l.reject(&:empty?).join(' | ') rescue l.inspect}", l[0] =~ /Heals (\d+) HP/ && l[2] == ($1.to_i > need ? "#{$1.to_i - need} HP wasted" : l[2])
pal.instance_variable_set(:@hp, 1); check "with a lot missing: #{D.heal_one(user, herb, pal)[2]}", D.heal_one(user, herb, pal)[2].start_with?("Nothing wasted")
pal.instance_variable_set(:@hp, pal.mhp); check "with nothing missing: #{(l = D.heal_one(user, heal, pal))[0]}, #{l[2]}", l[2].include?("wasted") && l[3] == :none
pal.add_state(55); check "with the status that stops it: #{(l = D.heal_one(user, herb, pal))[2]}", l[0] == "No effect"; pal.clear_states
pal.add_state(1); check "down: #{D.heal_one(user, herb, pal)[2]}; #{D.heal_one(user, $data_skills[33], pal)[0]}", D.heal_one(user, herb, pal)[0] == "No effect" && D.heal_one(user, $data_skills[33], pal)[0].start_with?("Brings back")
pal.clear_states; pal.instance_variable_set(:@hp, 5)

BattleManager.instance_variable_set(:@actor_index, 0); user.make_actions
box = win(b, :@damagepreview_window); allies = win(b, :@actor_window); items = win(b, :@item_window)
user.input.set_item(herb.id); allies.refresh; allies.show.activate; allies.select(1); b.damagepreview_refresh
check "picking an ally: #{texts(box)}", box.visible && texts(box).include?("Heals") && box.y + box.height == allies.y
user.instance_variable_set(:@hp, user.mhp); allies.select(0); b.damagepreview_refresh; check "  yourself, at full HP: #{texts(box)}", texts(box).include?("wasted")
user.input.set_item($data_items.compact.find { |i| !i.name.empty? && i.for_friend? && i.need_selection? && !D.heals?(i) }.id); b.damagepreview_refresh; check "  an item that doesn't heal: nothing", !box.visible
user.input.set_item(herb.id); set(D, false, :HEALING); b.damagepreview_refresh; check "  it can be switched off", !box.visible; set(D, true, :HEALING)
allies.deactivate; allies.hide
all = $data_skills[29]; list = win(b, :@skill_window); list.actor = user; list.instance_variable_set(:@data, [all])
class << list; def item; @data[0]; end; def item_max; 1; end; end
list.instance_variable_set(:@visible, true); list.visible = true; list.activate; list.instance_variable_set(:@index, 0); b.damagepreview_refresh
check "healing everyone, in the list: #{texts(box)}", box.visible && texts(box).include?("Heals everyone by") && texts(box).include?("wasted")
wide = []
heals.each { |s| [0, 1].each { |full| $game_party.members.each { |m| m.instance_variable_set(:@hp, full == 1 ? m.mhp : 1) }
  box.show_lines(s.need_selection? ? D.heal_one(user, s, pal) : D.heal_all(user, s), 0); wide.concat(box.contents.ops.select { |o| o[0] == 'text' && o[5].strip.size > 0 && o[11] > o[3] * 1.05 }.map { |o| o[5] }) } }
check "every line fits#{wide.first(3).inspect unless wide.empty?}", wide.empty?
list.deactivate; list.visible = false

mana = $data_items[2]; pal.instance_variable_set(:@hp, 1); pal.instance_variable_set(:@mp, pal.mmp - 1)
check "MP: #{(l = D.heal_one(user, mana, pal))[0]}, #{l[2]}", l[2] == "#{D.healing(user, mana, pal)[2] - 1} MP wasted"
pal.instance_variable_set(:@mp, 0); check "  nothing wasted when it's empty", D.heal_one(user, mana, pal)[2].start_with?("Nothing wasted")
low, high = D.healing(user, heal, pal); need = lambda { |n| pal.instance_variable_set(:@hp, pal.mhp - n); D.heal_one(user, heal, pal)[2] }
pal.define_singleton_method(:mhp) { 5000 }
check "between the lowest and highest: #{need[low + 10]}", need[low + 10] == "up to #{high - low - 10} HP wasted"
check "  below both: #{need[low - 10]}", need[low - 10] == "10-#{high - low + 10} HP wasted"
pair = [0, 1].map { Game_Enemy.new(0, $data_troops[three].members[0].enemy_id) }; pair[0].letter = "1"; pair[1].letter = "2"; pair.each { |e| e.plural = true }
area = $data_skills.compact.find { |s| D.attack?(s) && s.for_all? && !s.for_random? && s.stype_id == 2 }
q = D.numbers(user, area, pair[0]); pair.each { |e| e.define_singleton_method(:mhp) { 99_999 } }
pair[0].instance_variable_set(:@hp, q.low); pair[1].instance_variable_set(:@hp, q.high); l = D.everyone(user, area, pair)
check "everyone: #{l[2]}", l[2] == "Kills #{pair[0].name}. Might kill #{pair[1].name}"
OneHitKill.instance_variable_set(:@enabled, true); foe = $game_troop.members[0]
check "One-Hit Kill: #{D.one(user, $data_skills[user.attack_skill_id], foe)[0]}", D.one(user, $data_skills[user.attack_skill_id], foe)[0] == "#{foe.hp} damage"; OneHitKill.instance_variable_set(:@enabled, false)

puts "Turn Order: hits before you"
wrong = []; seen = Hash.new(0); fits = []; marks_off = []
[[], [13], [21, 19, 28]].each do |friends|
  $data_troops.compact.select { |t| t.members.size > 0 }.sample(80, :random => Random.new(2)).each do |t|
    fresh(27); friends.each { |i| $game_party.add_actor(i) }
    b = fight(t.id)
    who = nil; 30.times { who = next_turn(b); break if who.actor?; who.ap = 0 }
    next unless who.actor?
    BattleManager.instance_variable_set(:@actor_index, who.index)
    strip = win(b, :@turnorder_window); strip.show_order(0)
    # The marks: every enemy drawn before your next turn, nobody after it.
    names = ops_now = strip.contents.ops.select { |o| o[0] == 'text' && o[5] != "→" && o[5] !~ /before you/ }.map { |o| o[5] }
    order = TurnOrder.forecast(40)[0, names.size]; again = order[1..-1].index(who); again = again ? again + 1 : names.size
    want = order[0...again].count { |x| x.enemy? && x.movable? }
    got  = strip.contents.ops.count { |o| o[0] == 'fill' && o[4] == 22 }
    marks_off << [t.id, got, want] unless got == want
    say = texts(strip)[/(\d+|No) hits? before you/, 1]
    ops = strip.contents.ops.select { |o| o[0] == 'text' }; marked = strip.contents.ops.count { |o| o[0].to_s.include?('fill') && o[4].to_i == 22 }
    fits << t.id if ops.any? { |o| o[5].strip.size > 0 && (o[11] > o[3] * 1.05 || o[1] + o[3] > strip.contents.width) }
    order = TurnOrder.forecast(40)
    who.ap = 0; hits = 0
    40.times { x = next_turn(b); break if x == who; hits += 1 if x.enemy? && x.movable?; x.ap = 0 }
    say = say == "No" ? 0 : say && say.to_i
    seen[hits] += 1
    wrong << [t.id, say, hits] unless say == hits || (say.nil? && !order[1..-1].include?(who))
  end
end
check "right in #{seen.values.inject(:+)} fights (hits: #{seen.sort.inspect})#{wrong.first(4).inspect unless wrong.empty?}", wrong.empty? && seen.size > 2
check "  the red marks are on those and no others#{marks_off.first(3).inspect unless marks_off.empty?}", marks_off.empty?
check "  and it all fits#{fits.first(4).inspect unless fits.empty?}", fits.empty?
strip = win(b, :@turnorder_window); set(TurnOrder, false, :COUNT); strip.show_order(0); check "  it can be switched off", !texts(strip).include?("before you"); set(TurnOrder, true, :COUNT)

puts "Enemy Weaknesses: in the skill list"
fresh(27); hero = $game_party.members[0]
spells = $data_skills.compact.select { |s| s.stype_id == 2 && !s.name.empty? && s.damage.to_hp? && s.for_opponent? && s.damage.element_id > 0 }
spells.each { |s| hero.learn_skill(s.id) }
bad = []; marks = 0
$data_troops.compact.select { |t| t.members.size > 0 }.sample(60, :random => Random.new(3)).each do |t|
  b = fight(t.id); $game_party.instance_variable_set(:@in_battle, true)
  w = win(b, :@skill_window); w.actor = hero; w.stype_id = 2; w.show
  ops = w.contents.ops.select { |o| o[0] == 'text' }
  win(w, :@data).each_with_index do |s, i|
    r = w.item_rect(i); said = ops.select { |o| o[2].to_i == r.y && o[1].to_i.between?(r.x, r.x + r.width) && o[5] =~ /\AWeak/ }.map { |o| o[5] }.last
    weak = $game_troop.alive_members.select { |e| e.element_rate(s.damage.element_id) > 1.0 }.size
    weak = 0 unless s.for_opponent? && s.damage.to_hp? && s.damage.element_id > 0
    want = weak == 0 ? nil : weak == $game_troop.alive_members.size ? "Weak" : "Weak #{weak}"
    marks += 1 if said; bad << [t.id, s.name, said, want] unless said == want || s.damage.element_id < 0
  end
end
check "marked exactly when it's a weakness (#{marks} marks)#{bad.first(3).inspect unless bad.empty?}", bad.empty? && marks > 20
pair = $data_troops.compact.find { |t| t.members.size >= 2 && (e = t.members.map { |m| Game_Enemy.new(0, m.enemy_id) }; spells.any? { |s| e.map { |x| x.element_rate(s.damage.element_id) > 1 }.uniq.size == 2 }) }
if pair
  b = fight(pair.id); $game_party.instance_variable_set(:@in_battle, true); w = win(b, :@skill_window); w.actor = hero; w.stype_id = 2; w.show
  was = texts(w).scan(/Weak \d|Weak/); w.hide; $game_troop.members.find { |e| spells.any? { |s| e.element_rate(s.damage.element_id) > 1 } }.hp = 0; w.show
  check "  once one of them is dead, it's drawn again (#{was.uniq.inspect} to #{texts(w).scan(/Weak \d|Weak/).uniq.inspect})", texts(w).scan(/Weak \d|Weak/) != was
end
set(EnemyWeakness, false, :IN_LIST); w.hide; w.show; check "  it can be switched off", !texts(w).include?("Weak"); set(EnemyWeakness, true, :IN_LIST)
w = Window_SkillList.new(0, 0, 400, 300); $game_party.instance_variable_set(:@in_battle, false); w.actor = hero; w.stype_id = 2; w.refresh; check "  the menu's list is as always", !texts(w).include?("Weak")

puts "Enemy HP Display: turns of statuses"
b = fight(three); foe = $game_troop.members[0]
Pic = Struct.new(:battler, :x, :y, :height); pics = $game_troop.members.map { |e| Pic.new(e, 100 + 150 * e.index, 280, 90) }
bar = Sprite_EnemyStatus.new(Viewport.new, pics)
nums = lambda { bar.bitmap.ops.select { |o| o[0] == 'text' && o[4] == 15 }.map { |o| o[5] } }
bar.update; check "no statuses: no numbers", nums.call.empty?
foe.add_state(2); foe.add_state(3); foe.add_state(8); foe.add_buff(2, 4)
left = lambda { foe.states.map { |s| n = win(foe, :@state_turns)[s.id]; s.auto_removal_timing == 0 ? nil : n }.compact + [win(foe, :@buff_turns)[2]] }
bar.update; check "poison has none, the others have theirs (#{nums.call.inspect})", nums.call == left.call.map(&:to_s) && nums.call.size == 3
first = nums.call; foe.atb_state_on_action_end; bar.update; check "  after the enemy's turn: one less (#{nums.call.inspect})", nums.call.map(&:to_i) == left.call && nums.call != first
ends = win(foe, :@state_turns)[3]; ends.times { check("  blind until its count is over", foe.state?(3)) if ends == 0; foe.atb_state_on_action_end }; check "  and when it reaches 0, the status is gone", !foe.state?(3)
set(EnemyHPDisplay, false, :TURNS); foe.add_state(3); bar.update; check "it can be switched off", nums.call.empty?; set(EnemyHPDisplay, true, :TURNS)
[4, 5, 6, 7].each { |i| foe.add_state(i) }; bar.instance_variable_set(:@page_count, 0); foe.hp -= 1; bar.update; one = nums.call; 61.times { bar.update }; check "more than four: the numbers change with the icons (#{one.inspect}, #{nums.call.inspect})", one.size <= 4 && nums.call.size <= 4 && one != nums.call

# Enemies that stand close together: every bar can be read.
[[100, 40], [200, 60], [150, 84], [150, 86], [100, 200]].each do |x, apart|
  close = $game_troop.members.first(3).each_with_index.map { |e, i| e.hp = [e.hp, 1].max; Pic.new(e, x + apart * i, 280, 90) }
  bar = Sprite_EnemyStatus.new(Viewport.new, close); bar.update
  rows = bar.bitmap.ops.select { |o| o[0] == 'fill' && o[3] == Saba::SesUi::BAR_WIDTH + 4 }.map { |o| o[1, 4] }
  touch = rows.each_cons(2).select { |p, q| p[0] < q[0] + q[2] && q[0] < p[0] + p[2] && p[1] < q[1] + q[3] && q[1] < p[1] + p[3] }
  check "bars #{apart} apart: #{touch.empty? ? 'none on top of its neighbour' : touch.inspect}#{', all on one line' if rows.map { |q| q[1] }.uniq.size == 1}", rows.size == close.count { |q| q.battler.alive? } && touch.empty? && (apart < 85 || apart == 86 || rows.map { |q| q[1] }.uniq.size == 1)
end
finish
