# Loadouts, with real key presses.
require_relative 'harness'
require_relative 'real_keys'
require_relative 'talk'
class Scene_MenuBase; def create_background; end; def dispose_background; end; end
def win(s, n); s.instance_variable_get(n); end
def on_map?; SceneManager.scene.is_a?(Scene_Map); end
def key(*keys); keys.each { |k| s = SceneManager.scene; next if s.is_a?(Scene_Map); $HELD = []; Input.update; $HELD = [k]; s.update; $HELD = []; 3.times { s.update if SceneManager.scene.equal?(s); c = win(s, :@command_window); c.openness = c.active ? 255 : 0 if c } }; end
def show; map_scene; $HELD = []; Input.update; SceneManager.call(Scene_Loadouts); s = SceneManager.scene; s.start; s; end
def on; H[0].equips.map { |e| e && e.name }; end
L = Loadouts; H = []
def bag; ($data_weapons + $data_armors).compact.map { |x| [x, $game_party.item_number(x) + H[0].equips.count { |e| e.equal?(x) }] }.select { |_, n| n > 0 }.map { |x, n| [x.class, x.id, n] }; end
fresh(27); H[0] = hero = L.hero
GodMode.instance_variable_set(:@enabled, false)   # it would keep the HP up
check "it's your own character", (1..4).include?(hero.id)
wn = lambda { |n| $data_weapons.compact.find { |x| x.name == n } }; an = lambda { |n| $data_armors.compact.find { |x| x.name == n } }
sword = wn["Knight's Sword"]; dagger = wn["Thief's Dagger"]; rings = $data_armors.compact.select { |a| a.etype_id == 4 && !a.name.empty? && hero.equippable?(a) }.first(6)
gear = $data_armors.compact.select { |a| [1, 2, 3].include?(a.etype_id) && !a.name.empty? && hero.equippable?(a) }.group_by { |a| a.etype_id }
([dagger] + rings + gear.values.map { |g| g.first(2) }.flatten).each { |x| $game_party.gain_item(x, 1) }
L.slots.each { |i| hero.change_equip(i, nil) }
check "what you can change: weapon and four rings", L.slots == [0, 4, 5, 6, 7]
all = bag.sort_by(&:inspect)
hero.change_equip(0, sword); rings[0, 4].each_with_index { |r, i| hero.change_equip(4 + i, r) }
first = on
s = show; key(:C)
check "an empty one: Enter offers to save", win(s, :@command_window).active && win(s, :@command_window).current_symbol == :save
key(:C); check "  Enter saves what's on", L.sets[0] && win(s, :@list_window).active
hero.change_equip(0, dagger)
[rings[3], rings[0], rings[4], nil].each_with_index { |r, i| hero.change_equip(4 + i, nil) }
[rings[3], rings[0], rings[4], nil].each_with_index { |r, i| hero.change_equip(4 + i, r) }
second = on
key(:DOWN, :C, :C); check "a second one", L.sets[1] && L.current == 1
key(:UP, :C, :C); check "Enter, Enter puts the first one on#{[first, on].inspect if on != first}", on == first
check "  even with rings on other fingers", on[4, 4] == rings[0, 4].map(&:name)
key(:DOWN, :C, :C); check "  and back", on == second
check "  nothing lost or doubled", bag.sort_by(&:inspect) == all
key(:B); check "Esc closes it", on_map?

scene = SceneManager.scene
press = lambda { |*vk| L.clear_request; $KEYS_DOWN = vk; Input.update; $KEYS_DOWN = []; Input.update; scene.loadouts_check_key; [on, SceneManager.scene] }
t = L::SWAP_KEY
check "T: the next set, on the map", press[t][0] == first && L.current == 0
check "  and round again", press[t][0] == second
check "  a line says what you put on", win(scene, :@loadouts_line).bitmap.ops.any? { |o| o[0] == 'text' && o[5].include?("Loadout 2: Thief's Dagger") }
200.times { scene.loadouts_fade }; check "  and fades", win(scene, :@loadouts_line).opacity <= 10
$game_message.visible = true; check "  not during a conversation", press[t][0] == second; $game_message.visible = false
$game_system.menu_disabled = true; check "  not where the game closes the menu", press[t][0] == second; $game_system.menu_disabled = false
ModMenu.hotkeys = false; check "  not with the hotkeys off", press[t][0] == second; ModMenu.hotkeys = true
check "  not with Ctrl", press[0x11, t][0] == second
check "Shift+T opens the list", press[0x10, t][1].is_a?(Scene_Loadouts); map_scene; scene = SceneManager.scene

hp = hero.mhp; big = $data_armors.compact.select { |a| a.etype_id == 4 && hero.equippable?(a) && a.features.any? { |f| f.code == 21 && f.data_id == 0 && f.value > 1 } }[0]
if big
  $game_party.gain_item(big, 1); hero.change_equip(4, big); hero.hp = hero.mhp; L.save(2); full = hero.hp; L.wear(1); L.wear(2)
  check "HP isn't topped up by swapping (#{full}, then #{hero.hp})", hero.hp <= full && hero.hp > 0
  hero.hp = 1; L.wear(1); L.wear(2); check "  and low HP stays as it is", hero.hp == 1; hero.recover_all; L.clear(2)
end
L.wear(1); plus = wn["Knight's Sword+4"]; $game_party.lose_item(sword, 1); $game_party.gain_item(plus, 1)
lost = L.wear(0); check "a reinforced sword is still the same sword", on[0] == "Knight's Sword+4" && lost.empty?
L.wear(1); $game_party.lose_item(plus, 1); $game_party.lose_item(rings[2], $game_party.item_number(rings[2])); lost = L.wear(0)
check "what's gone is named (#{lost.map(&:name).join(', ')})", lost.include?(rings[2]) && lost.include?(sword)
check "  and the old weapon stays on", on[0] == "Thief's Dagger"
check "  the line says so", (L.wear(1); L.swap).include?("missing: Knight's Sword")

$data_skills.compact.select { |k| k.stype_id == 2 && !k.name.empty? }.first(5).each { |k| hero.learn_skill(k.id) }
spells = L.spells.map(&:id); L.wear(1); s = show; key(:C, :DOWN, :DOWN, :C)
check "Spells opens", win(s, :@spells_window).active && !win(s, :@command_window).active
key(:DOWN, :C); check "  Enter leaves the second one out", L.sets[1][:hide] == [spells[1]]
key(:B); check "  Esc goes back to the menu", win(s, :@command_window).active; key(:B, :B); check "  and out", on_map?
w = Window_BattleSkill.new(Window_Help.new, Viewport.new); w.actor = hero; w.stype_id = 2
list = lambda { w.refresh; win(w, :@data).compact.map(&:id) }
check "in battle it isn't in the list", list.call == spells - [spells[1]]
new = $data_skills.compact.select { |k| k.stype_id == 2 && !k.name.empty? }[7]; hero.learn_skill(new.id); check "  a new spell is", list.call.include?(new.id)
L.wear(0); check "  with the other set on, all are", list.call.include?(spells[1])
m = Window_SkillList.new(0, 0, 300, 300); m.actor = hero; m.stype_id = 2; L.wear(1); m.refresh; check "  the menu always shows all", win(m, :@data).compact.map(&:id).include?(spells[1])
saved = Marshal.load(Marshal.dump($game_system)); check "it's kept in the save", saved.instance_variable_get(:@loadouts) == L.sets
s = show; key(:C, :UP, :C); check "Clear empties it", L.sets[1].nil? && L.current.nil?; key(:B)
L.sets.clear; check "with none saved, T says how: #{L.swap}", L.swap.include?("Shift+T")
finish
