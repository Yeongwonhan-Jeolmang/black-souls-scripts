# Remote Ezwald, Shop Anywhere, Choice Notes and Enemy Weaknesses, with the
# game's own data, windows and real key presses.
require_relative 'harness'
require_relative 'real_keys'
require_relative 'talk'
class Scene_MenuBase; def create_background; end; def dispose_background; end; end
def key(*keys); keys.each { |k| s = SceneManager.scene; next if s.is_a?(Scene_Map); $HELD = []; Input.update; $HELD = [k]; s.update; $HELD = []; 3.times { s.update if SceneManager.scene.equal?(s) } }; end
def show(klass); map_scene; $HELD = []; Input.update; SceneManager.call(klass); s = SceneManager.scene; s.start; s; end
def win(s, n); s.instance_variable_get(n); end
def on_map?; SceneManager.scene.is_a?(Scene_Map); end
def texts(w); w.contents.ops.select { |o| o[0] == 'text' }.map { |o| o[5] }.join(' | '); end
[NoHScenes, NoSin, SkeletonKey, NoDeadlines, LoyalCompanions, KeepLevelling].each { |m| set(m, false) }

puts "Remote Ezwald"
fresh(27); var(38, 3); $game_party.gain_gold(12_000)
s = show(Scene_RemoteEzwald); key(:C); check "before you've met him: nothing (#{RemoteEzwald.problem})", $game_variables[38] == 3 && $game_party.gold == 12_000
key(:B); check "  Esc closes it", on_map?
ss(15, 10, "A"); s = show(Scene_RemoteEzwald); key(:C)
check "Enter removes one Sin for 5,000", $game_variables[38] == 2 && $game_party.gold == 7000
check "  with 7,000 left, 'more' is only for one", !win(s, :@command_window).command_enabled?(1)
key(:C); check "  a second one, then the souls run out", $game_variables[38] == 1 && $game_party.gold == 2000 && RemoteEzwald.problem.include?("5,000")
key(:C, :UP, :C); check "  and nothing more happens", $game_variables[38] == 1 && $game_party.gold == 2000 || on_map?
$game_party.gain_gold(100_000); var(38, 7); s = show(Scene_RemoteEzwald); key(:DOWN, :C)
check "all 7 at once for 35,000", $game_variables[38] == 0 && $game_party.gold == 67_000
var(38, 2); sw(167); check "when he's dead: #{RemoteEzwald.problem}", RemoteEzwald.most == 0
set(RemoteEzwald, true, :WITHOUT_HIM); check "  'Without him' still works", RemoteEzwald.most == 2; set(RemoteEzwald, false, :WITHOUT_HIM)
real = load_data('Data/Map015.rvdata2').events[10].pages[1].list
check "same price as the game's own", real.any? { |c| c.code == 125 && c.parameters == [1, 0, RemoteEzwald::PRICE] }

puts "Shop Anywhere"
names = lambda { ShopAnywhere.open_shops.map { |x, g| g ? x.name : "(#{x.name})" } }
fresh(27); check "new game: nobody", names.call.empty?
s = show(Scene_ShopAnywhere); key(:C); check "  an empty list doesn't crash, Esc closes it", !on_map? && (key(:B); on_map?)
sw(13); check "the Prayer Master after the first talk", names.call == ["Prayer Master"]
size = lambda { ShopAnywhere.goods(ShopAnywhere::SELLERS[0])[0].size }
a = [0, 1, 3, 7, 12].map { |n| var(11, n); size.call }
check "  his goods grow with the bosses: #{a.inspect}", a == [3, 5, 13, 22, 22]
ss(11, 18, "B"); sw(89); ss(10, 26, "A"); sw(111); sw(106); sw(214); ss(119, 7, "B"); ss(57, 20, "A"); var(11, 1)
check "everyone but Donell: #{names.call.join(', ')}", names.call.size == 8 && !names.call.include?("Sinful Donell")
map_scene; it = Game_Interpreter.new; $game_map.setup(82); it.setup(ev(66).instance_variable_get(:@event).pages[0].list, 66)
200.times { it.update; $game_message.choice_proc.call(0) if $game_message.choice?; $game_message.clear; break if SceneManager.scene.is_a?(Scene_Shop) }
check "Donell once you've been in his shop", SceneManager.scene.is_a?(Scene_Shop) && names.call.size == 9
bad = ShopAnywhere::SELLERS.reject { |x| (g = ShopAnywhere.goods(x)) && g[0].all? { |q| [$data_items, $data_weapons, $data_armors][q[0]][q[1]] } && [true, false].include?(g[1]) }
check "  all nine sell real things", bad.empty?
check "  Hein's price is his own (20,000)", ShopAnywhere.goods(ShopAnywhere::SELLERS[7])[0][0][2, 2] == [1, 20_000]
$game_party.gain_gold(100_000); s = show(Scene_ShopAnywhere); key(:DOWN, :C)
check "Down, Enter opens a shop: #{texts(win(SceneManager.scene, :@help_window) || win(s, :@list_window))[0, 0]}Nameless Trader's", SceneManager.scene.is_a?(Scene_Shop) && win(SceneManager.scene, :@goods)[0][1] == 8
s = SceneManager.scene; s.start; p win(s,:@goods)[0]; had = item(8); key(:C, :C, :C); check "  and you can buy there", item(8) == had + 1
key(:B, :B) ; 3.times { key(:B) if SceneManager.scene.equal?(s) }
s = SceneManager.scene; check "  Esc goes back to the list", s.is_a?(Scene_ShopAnywhere); s.start
check "  on the same row", win(s, :@list_window).index == 1; key(:B); check "  Esc closes that", on_map?
sw(166); s = show(Scene_ShopAnywhere); check "a dead seller you never bought from isn't listed", !texts(win(s, :@list_window)).include?("Nameless")
ShopAnywhere.log["Nameless Trader"] = true; s = show(Scene_ShopAnywhere); key(:DOWN, :C)
check "  one you did buy from is greyed out and closed", texts(win(s, :@list_window)).include?("No longer there") && SceneManager.scene.equal?(s)
set(ShopAnywhere, true, :GONE_TOO); check "  'Gone sellers too' opens it", names.call.include?("Nameless Trader"); set(ShopAnywhere, false, :GONE_TOO)
Marshal.load(Marshal.dump($game_system)); check "  the save still works", true

puts "Hotkeys"
fresh(27)
[[RemoteEzwald, :remoteezwald_check_open, Scene_RemoteEzwald], [ShopAnywhere, :shopanywhere_check_open, Scene_ShopAnywhere]].each do |m, look, klass|
  open = lambda { |*keys| map_scene; s = SceneManager.scene; press_here(*keys); s.send(look); SceneManager.scene.is_a?(klass) }
  check "#{m}: its key opens it on the map", open.call(m::OPEN_KEY)
  check "  not with Shift or Ctrl", !open.call(0x10, m::OPEN_KEY) && !open.call(0x11, m::OPEN_KEY)
  $game_message.visible = true; check "  not during a conversation", !open.call(m::OPEN_KEY); $game_message.visible = false
  ModMenu.hotkeys = false; check "  not with the hotkeys off", !open.call(m::OPEN_KEY); ModMenu.hotkeys = true
end

puts "Choice Notes"
note = lambda do |map, id, page, index = 0|
  $game_map.setup(map); list = load_data(sprintf('Data/Map%03d.rvdata2', map)).events[id].pages[page - 1].list
  at = list.each_index.select { |i| list[i].code == 102 }[index]
  it = Game_Interpreter.new; { :@map_id => map, :@event_id => id, :@list => list, :@index => at }.each { |a, b| it.instance_variable_set(a, b) }
  before = Marshal.dump([$game_switches, $game_variables, $game_self_switches, $game_party, $game_player])
  ChoiceNotes.read(it, list[at].parameters)
  $clean = false unless before == Marshal.dump([$game_switches, $game_variables, $game_self_switches, $game_party, $game_player])
  Hash[ChoiceNotes.notes.map { |t, l| [t, l.map(&:first)] }]
end
$clean = true
fresh(10); var(38, 2)
check "Ezwald: #{(n = note.call(15, 10, 2, 1)).inspect}", n == { "Please do" => ["You don't have enough"] } || n["Kill"][0] == "Ezwald can't remove Sins anymore"
check "  no souls: nothing about removing one", !n["Please do"]
$game_party.gain_gold(9000); check "  with souls it says what you pay", note.call(15, 10, 2, 1)["Please do"] == ["-5,000 souls", "-1 Sin"]
check "Elisabeth's reward", (n = note.call(10, 26, 4)) && n["Give me souls"][0, 2] == ["Elisabeth won't join you", "Locks ending A"] && n["Give me souls"].size == 6 && n["There's no need"] == ["Elisabeth joins you"]
check "Red Hood's question: #{note.call(10, 32, 1).inspect}", note.call(10, 32, 1).keys == ["Try talking"]
check "Goose: forgiving loses her", note.call(118, 4, 1, 1)["Forgive her"] == ["Goose leaves for good", "Locks ending A"]
set(LoyalCompanions, true); check "  not with Loyal Companions", note.call(118, 4, 1, 1)["Forgive her"] == ["Goose stays with you"]; set(LoyalCompanions, false)
check "Baphomet", note.call(133, 7, 3)["Kill"].include?("Locks ending D")
set(ChoiceNotes, false, :ENDINGS); check "  endings can be left out", !note.call(133, 7, 3)["Kill"].join.include?("ending"); set(ChoiceNotes, true, :ENDINGS)
set(NoSin, true); check "No Sin on: no '+1 Sin'", !note.call(133, 7, 3)["Kill"].join.include?("Sin"); set(NoSin, false)
var(34, 3); ss(53, 5, "A"); w = ChoiceNotes::Walk.new(53, 5); w.set_variables([34, 34, 1, 0, 1])
check "the 4th princess: #{w.lines.map(&:first).inspect}", w.lines.map(&:first) == ["Too late for Elma, Jeanne, Catherine", "Locks ending A"]
set(NoDeadlines, true); check "  not with No Deadlines", w.lines.empty?; set(NoDeadlines, false)
sw(118); sw(207); sw(214); check "  nor when they're with you", w.lines.empty?
broken = 0; count = 0
Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].sort.each do |f|
  m = f[/\d+(?=\.)/].to_i
  load_data(f).events.each { |id, e| e.pages.each { |q| q.list.each_with_index { |c, i|
    next unless c.code == 102
    it = Game_Interpreter.new; { :@map_id => m, :@event_id => id, :@list => q.list, :@index => i }.each { |a, b| it.instance_variable_set(a, b) }
    count += 1; begin; ChoiceNotes.read_choices(it, c.parameters); rescue StandardError; broken += 1; end } } }
end
check "all #{count} questions in the game can be read", count > 400 && broken == 0
check "looking never changes anything", $clean

# In the game's own message window.
def ask(map, id, page, index, *keys)
  $game_map.setup(map); $game_message.clear; w = Window_Message.new; it = Game_Interpreter.new; map_scene
  list = Marshal.load(Marshal.dump(load_data(sprintf('Data/Map%03d.rvdata2', map)).events[id].pages[page - 1].list))
  at = list.each_index.select { |i| list[i].code == 102 }[index]
  it.setup(list, id); { :@index => at, :@indent => list[at].indent }.each { |a, b| it.instance_variable_set(a, b) }
  Fiber.new { it.instance_variable_set(:@params, list[at].parameters); it.setup_choices(list[at].parameters); it.command_101 if false }.resume
  $game_message.add("Well?"); $game_message.position = 2; c = w.instance_variable_get(:@choice_window)
  step = lambda { Input.update; w.update }
  300.times { step.call; break if c.active && c.open? }
  $shots = []
  keys.each do |k|
    hit = lambda { |x| $HELD = [x]; step.call; $HELD = []; 3.times { step.call } }
    k.is_a?(Integer) ? 9.times { c.index == k ? break : hit.call(c.index < k ? :DOWN : :UP) } : hit.call(k)
    n = c.instance_variable_get(:@choicenotes_window)
    t = c.instance_variable_get(:@killconfirm_title)
    box = lambda { |q| q && !q.disposed? ? [q.x, q.y, q.width, q.height] : nil }
    $shots << [n && !n.disposed? ? texts(n) : nil, box.call(n), box.call(t), box.call(c)]
  end
  w
end
def apart?(*b); b.compact.combination(2).all? { |p, q| p[0] + p[2] <= q[0] || q[0] + q[2] <= p[0] || p[1] + p[3] <= q[1] || q[1] + q[3] <= p[1] }; end
def inside?(b); b && b[0] >= 0 && b[1] >= 0 && b[0] + b[2] <= 640 && b[1] + b[3] <= 480; end
fresh(10); w = ask(10, 26, 4, 0, 0, 1, 2)
check "the note follows the cursor", $shots.map { |x| x[0] }.join(' / ') =~ /won't join.*Green Soul.*joins you/
check "  and stays clear of the choices, on the screen", $shots.all? { |x| inside?(x[1]) && apart?(*x[1, 3]) }
w.dispose; check "  and goes when the message does", win(win(w, :@choice_window), :@choicenotes_window).nil?
set(KillConfirm, true); w = ask(133, 7, 3, 0, 0, 1, 2); k = $shots.index { |x| x[0].to_s.include?("Baphomet") }
w.dispose; w = ask(133, 7, 3, 0, k, :C, 1) if k
check "with Kill Confirm it stays while you're asked, above the question", k && $shots[2][0].include?("Baphomet") && $shots[2][2] && inside?($shots[2][1]) && apart?(*$shots[2][1, 3])
w.dispose; set(ChoiceNotes, false); w = ask(10, 26, 4, 0, 0); check "off: no note", $shots[0][0].nil?; w.dispose; set(ChoiceNotes, true)

puts "Enemy Weaknesses"
class AnySpriteset; def method_missing(*a); nil; end; def respond_to?(*a); true; end; end
class << Graphics; def frame_rate; 60; end; end unless Graphics.respond_to?(:frame_rate) && Graphics.frame_rate
fresh(27); tr = $data_troops.compact.find { |t| t.members.size >= 3 }
BattleManager.setup(tr.id, true, true); SceneManager.call(Scene_Battle); b = SceneManager.scene
b.instance_variable_set(:@spriteset, AnySpriteset.new); b.create_all_windows
panel = win(b, :@enemyweakness_window); target = win(b, :@enemy_window); cmd = win(b, :@actor_command_window)
look = lambda { |*vk| $KEYS_DOWN = vk; Input.update; b.enemyweakness_refresh; $KEYS_DOWN = []; Input.update; b.enemyweakness_refresh; panel.visible && texts(panel) }
cmd.openness = 255; cmd.activate
check "choosing a command: nothing until you press I", !look.call
i = EnemyWeakness::OPEN_KEY; seen = 4.times.map { look.call(i) }
check "  I looks at the three enemies one by one, then closes", seen[0].include?("1/3") && seen[1].include?("2/3") && seen[2].include?("3/3   I: close") && !seen[3]
look.call(i); cmd.deactivate; check "  it goes away when the turn starts", !look.call; cmd.activate; check "  and doesn't come back by itself", !look.call
target.refresh; target.show; target.activate; target.select(1); t = look.call
check "picking a target shows it at once: #{t}", t && t.include?($game_troop.alive_members[1].name)
check "  at the top, clear of the target list", inside?([panel.x, panel.y, panel.width, panel.height]) && apart?([panel.x, panel.y, panel.width, panel.height], [target.x, target.y, target.width, target.height]) && panel.z > win(b, :@skill_window).z
set(EnemyWeakness, false, :ON_TARGET); check "  that can be switched off", !look.call; set(EnemyWeakness, true, :ON_TARGET)
set(EnemyWeakness, false); check "  and all of it", !look.call; set(EnemyWeakness, true)
wrong = []; wide = 0
$data_enemies.compact.each do |d|
  next if d.name.to_s.empty?
  e = Game_Enemy.new(0, d.id); l = EnemyWeakness.lines(e); panel.draw(e, "", l)
  EnemyWeakness::ELEMENTS.each { |id, n| r = e.element_rate(id); row = r > 1 ? 0 : r <= 0 ? 2 : r < 1 ? 1 : nil; (0..2).each { |q| wrong << [d.id, n] if (l[q][1] =~ /\b#{n}\b/ ? true : false) != (q == row) } }
  EnemyWeakness::STATES.each { |id, n| works = e.state_rate(id) > 0 && !e.state_resist?(id); s = l[3][1]
    said = s == "Immune to all" ? false : s.start_with?("Only") ? s.include?(n) : s.start_with?("All but") ? !s[/All but [^(]*/].include?(n) : true
    wrong << [d.id, n] if said != works
    shown = !works || s.start_with?("Only") ? nil : s[/(\d+)%: [^;)]*\b#{n}\b/, 1] || s[/(?:each|the rest) (\d+)%/, 1] || "100"
    wrong << [d.id, n, shown] if shown && shown.to_i != (e.state_rate(id) * 100).round }
  ($wide ||= []).concat(panel.contents.ops.select { |o| o[0] == 'text' && o[5].strip.size > 0 && o[11] > o[3] * 1.12 }.map { |o| [o[5], o[11], o[3]] }); wide = $wide.size
end
check "right for all #{$data_enemies.compact.count { |d| !d.name.to_s.empty? }} enemies#{wrong.empty? ? '' : ': ' + wrong.first(4).inspect}", wrong.empty?
check "  and every line fits#{': ' + $wide.uniq.first(4).inspect if $wide.any?}", wide == 0
foe = $game_troop.alive_members[0]; $data_enemies.compact.find { |d| (e = Game_Enemy.new(0, d.id)).element_rate(3) > 1 && (foe = e) }
puts "    e.g. #{foe.name}: #{EnemyWeakness.lines(foe).map { |x| x[0, 2].join(' ') }.join('; ')}"
finish
