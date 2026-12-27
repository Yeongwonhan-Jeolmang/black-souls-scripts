# Every mod's basics: hotkeys open/toggle the right thing, screens build,
# settings are read. Run it with all mods, or with one mod to test it alone.
require_relative 'harness'
menu = has('ModMenu')
check "Mod Menu absent", !defined?(ModSettings) unless menu
$game_switches[127] = $game_switches[128] = true   # two bonfires lit

if has('GodMode')
  b = GodMode.enabled?; press_sym(:F7)
  check "F7 toggles God Mode", GodMode.enabled? != b
  b = GodMode.enabled?; $KEYS_DOWN = [0x10]; press_sym(:F7); $KEYS_DOWN = []
  check "Shift+F7 does NOT toggle God Mode", GodMode.enabled? == b
end
if has('OneHitKill')
  b = OneHitKill.enabled?; press_sym(:F8)
  check "F8 toggles One-Hit Kill", OneHitKill.enabled? != b
  b = OneHitKill.enabled?; $KEYS_DOWN = [0x10]; press_sym(:F8); $KEYS_DOWN = []
  check "Shift+F8 does NOT toggle One-Hit Kill", OneHitKill.enabled? == b
end
if has('StealthMode')
  b = StealthMode.enabled?; press_vk(0x73)
  check "F4 toggles Stealth Mode", StealthMode.enabled? != b
  b = StealthMode.enabled?; press_vk(0x10, 0x73); press_vk(0x12, 0x73)
  check "Shift+F4 and Alt+F4 do NOT toggle Stealth Mode", StealthMode.enabled? == b
end
check "Always Escape #{menu ? 'starts off with the menu' : 'is on by itself'}", AlwaysEscape.opt(:ENABLED) == !menu if has('AlwaysEscape')
%w[InfiniteFlasks FreeUpgrades].each { |n| check "#{n} #{menu ? 'starts off with the menu' : 'is on by itself'}", Object.const_get(n).opt(:ENABLED) == !menu if has(n) }
check "No Sin #{menu ? 'starts off with the menu' : 'is on by itself'}", NoSin.opt(:ENABLED) == !menu if has('NoSin')
check "Keep Souls #{menu ? 'starts off with the menu' : 'is on by itself'}", KeepSouls.opt(:ENABLED) == !menu if has('KeepSouls')

# mod, keys that open it, keys that must not, check method, scene
SCREENS = [
  ['ItemGiver',       [0x72],       [0x10, 0x72], :itemgiver_check_open,  :Scene_ItemGiver],
  ['SoulEditor',      [0x10, 0x7A], [0x7A],       :souleditor_check_open, :Scene_SoulEditor],
  ['QuestTracker',     [0x10, 0x72], [0x72],  :questtracker_check_open, :Scene_QuestTracker],
  ['FairyTaleTracker', [0x10, 0x73], [0x73],  :fairytracker_check_open, :Scene_FairyTaleTracker],
  ['BossTracker',      [0x10, 0x77], [0x77],  :bosstracker_check_open, :Scene_BossTracker],
  ['EndingTracker',    [0x10, 0x76], [0x76],  :endingtracker_check_open, :Scene_EndingTracker],
  ['ChestFinder',      [0x75], [0x10, 0x75],  :chestfinder_check_open, :Scene_ChestFinder],
  ['WorldMap',         [0x4E], [0x10, 0x4E],  :worldmap_check_open, :Scene_WorldMap],
  ['RouteFinder',      [0x52], [0x10, 0x52],  :routefinder_check_open, :Scene_RouteFinder],
  ['BonfireTeleport', [0x7A],       [0x10, 0x7A], :bonfiretp_check_open,  :Scene_BonfireTeleport],
  ['ModMenu',         [0x4D],       [0x4E],       :modmenu_check_open,    :Scene_ModMenu],
]
# Mods with a screen on a plain key needn't be in the list.
MOD_FILES.each do |f|
  name, src = File.basename(f, '.rb'), File.read(f, encoding: 'UTF-8')
  look, scene = src[/def (\w+_check_open)$/, 1], src[/SceneManager\.call\((Scene_\w+)\)\n  end/, 1]
  next if SCREENS.any? { |n, *_| n == name } || !look || !scene || !Object.const_get(name).const_defined?(:OPEN_KEY)
  key = Object.const_get(name)::OPEN_KEY
  SCREENS << [name, [key], [0x10, key], look.to_sym, scene.to_sym]
end
SCREENS.each do |name, keys, other, meth, scene|
  next unless has(name)
  mod = Object.const_get(name)
  press_vk(*keys)
  check "#{name}: its hotkey opens it", opened_by(meth) == Object.const_get(scene)
  built = (SceneManager.scene.start; 3.times { SceneManager.scene.update_basic }; true) rescue "#{$!.message} #{$!.backtrace[0]}"
  check "#{name}: screen builds#{built == true ? '' : " (#{built})"}", built == true
  press_vk(*other)
  check "#{name}: another key combination doesn't", !mod.requested?
  mod.clear_request
  SceneManager.instance_variable_set(:@scene, Scene_Menu.allocate)
  press_here(*keys)
  check "#{name}: a press outside the map doesn't open it later", opened_by(meth) == Scene_Map
  $game_map.interpreter.setup([RPG::EventCommand.new(230, 0, [60]), RPG::EventCommand.new])
  press_vk(*keys)
  check "#{name}: doesn't open during an event", opened_by(meth) == Scene_Map
  mod.clear_request; $game_map.interpreter.clear
end

if menu
  ModMenu.hotkeys = false
  SCREENS.each { |name, *_| Object.const_get(name).clear_request if has(name) }   # presses meant for another mod above
  if has('GodMode')
    b = GodMode.enabled?; press_sym(:F7)
    check "hotkeys switched off: F7 does nothing", GodMode.enabled? == b
  end
  if has('StealthMode')
    b = StealthMode.enabled?; press_vk(0x73)
    check "hotkeys switched off: F4 does nothing", StealthMode.enabled? == b
  end
  SCREENS.first(10).each do |name, keys, _, _, _|
    next unless has(name)
    press_vk(*keys)
    check "hotkeys switched off: #{name} stays closed", !Object.const_get(name).requested?
  end
  ModMenu.hotkeys = true
  ModMenu.entries.select { |e| e.available? && e.action }.each do |e|
    map_scene; SceneManager.call(Scene_ModMenu)
    ok = e.action.call
    built = (SceneManager.scene.start; true) rescue $!.message
    check "menu opens #{e.label}#{built == true ? '' : " (#{built})"}", ok && built == true
    SceneManager.scene.return_scene
    check "  ...and closing it returns to the map", SceneManager.scene.is_a?(Scene_Map)
  end
end
finish
