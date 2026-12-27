# The whole game as Game.exe loads it (the mods inserted above Main, or a
# built Scripts.rvdata2 given as the argument): Mod Menu contents, options,
# saving and restoring settings.
require_relative 'load_all'
File.delete('ModToggles.dat') if File.exist?('ModToggles.dat')
$fail = 0
def check(name, cond); puts "#{cond ? 'PASS' : 'FAIL'}  #{name}"; $fail += 1 unless cond; end
DataManager.load_database
DataManager.create_game_objects
$game_party.setup_starting_members
$game_map.setup(10)
check "every script loads", $LOAD_ERRORS.empty?

by = Hash[ModMenu.entries.map { |e| [e.label, e] }]
check "menu lists everything", by.keys == ['God Mode', 'One-Hit Kill', 'Stealth Mode', 'Keep Souls', 'Always Escape', 'No Sin', 'No Hunters', 'Infinite Flasks', 'Infinite Items', 'Free Upgrades', 'Skeleton Key', 'Peaceful Covenants', 'No Deadlines', 'Loyal Companions', 'Keep Levelling', 'Keep Everything', 'Kill Confirm', 'Choice Notes', 'No H-Scenes', 'Enemy HP Display', 'Enemy Weaknesses', 'Damage Preview', 'Turn Order', 'Exit Labels', 'Borderless Fullscreen', 'Hotkeys', 'Sin & Quest Tracker', 'Fairy Tale Tracker', 'Boss Tracker', 'Ending Tracker', 'World Map', 'Route Finder', 'Lost Souls Marker', 'Message Backlog', 'Chest Finder', 'Item Giver', 'Soul Editor', 'Bonfire Teleport', 'Remote Ezwald', 'Shop Anywhere', 'Loadouts']
check "nothing is marked as not installed", by.values.all?(&:available?)
keys = { 'God Mode' => 'F7', 'One-Hit Kill' => 'F8', 'Stealth Mode' => 'F4', 'Item Giver' => 'F3', 'Soul Editor' => 'Shift+F11', 'Bonfire Teleport' => 'F11', 'Keep Souls' => nil, 'Always Escape' => nil, 'No Sin' => nil,
         'Infinite Flasks' => nil, 'Free Upgrades' => nil, 'Sin & Quest Tracker' => 'Shift+F3', 'Fairy Tale Tracker' => 'Shift+F4', 'Boss Tracker' => 'Shift+F8', 'Ending Tracker' => 'Shift+F7', 'Chest Finder' => 'F6', 'Exit Labels' => nil, 'No H-Scenes' => nil, 'World Map' => 'N', 'Route Finder' => 'R', 'Message Backlog' => 'L', 'Infinite Items' => nil }
check "each row shows its hotkey", keys.all? { |l, k| by[l].key == k }

check "Keep Souls, Always Escape and Stealth Mode start off", !KeepSouls.opt(:ENABLED) && !AlwaysEscape.opt(:ENABLED) && !StealthMode.enabled?
check "No Sin, Infinite Flasks and Free Upgrades start off", [NoSin, InfiniteFlasks, InfiniteItems, FreeUpgrades].none? { |m| m.opt(:ENABLED) }
by['No Sin'].set.call(true)
check "No Sin switches on from the menu, Soul of Sinner still working", NoSin.opt(:ENABLED) && NoSin.opt(:SOUL_OF_SINNER) && by['No Sin'].options.size == 1
by['No Sin'].set.call(false)
by['Keep Souls'].set.call(true)
ModSettings.instance_variable_set(:@data, nil)        # as if the game restarted
check "Keep Souls on survives a restart", KeepSouls.opt(:ENABLED) == true
GodMode.set(false)
ModSettings.set(:mm_test, 1)
check "God Mode's on/off survives other settings being saved", load_data('ModToggles.dat')[:god_mode] == false
GodMode.set(true)

by['God Mode'].options.each do |o|
  was = o.get.call; o.set.call(!was)
  check "God Mode option '#{o.label}' switches", o.get.call == !was
  o.set.call(was)
end
check "Story tab hidden at first", ItemGiver.categories.none? { |_, s| s == :story }
by['Item Giver'].options[0].set.call(true)
check "...and shown with the option on", ItemGiver.categories.any? { |_, s| s == :story }
by['Item Giver'].options[0].set.call(false)

SceneManager.instance_variable_set(:@scene, sc = Scene_ModMenu.new); sc.start
list = sc.instance_variable_get(:@list); opts = sc.instance_variable_get(:@options)
list.select(0); sc.on_options; 8.times { opts.update }
check "options window opens for God Mode", opts.active && opts.item_max == 3
was = GodMode.opt(:BLOCK_MP_DAMAGE); opts.select(0); sc.on_option
check "an option switches from the window", GodMode.opt(:BLOCK_MP_DAMAGE) == !was
sc.on_option
puts($fail == 0 ? "  => ALL PASSED" : "  => #{$fail} FAILED")
exit($fail == 0 ? 0 : 1)
