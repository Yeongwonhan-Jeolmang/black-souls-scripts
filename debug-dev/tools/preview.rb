# Opens the mods' screens and saves what they draw, for preview.py to turn
# into pictures. Good for checking a layout without starting the game.
#
#   ruby tools/preview.rb && python tools/preview.py    -> work\preview\*.png
#   (PowerShell: run the two commands one after the other)
require_relative '../config'
ARGV.replace([])
require_relative '../emu/harness'
require_relative '../emu/snapshot'
require 'fileutils'
OUT = File.join(Cfg::ROOT, 'work', 'preview')
FileUtils.mkdir_p(OUT)

$keys = []
class << Input
  def trigger?(k); $keys.include?(k); end
  def repeat?(k);  $keys.include?(k); end
  def press?(k);   false;             end
end

# area = a map picture behind it all: [map, x, y, width, height on the screen, left, top, tiles wide, tiles high]
def save(name, area = nil, without = [])
  Snapshot.save(File.join(OUT, name + '.json'), area, without)
  puts name
end

def open_scene(scene)
  $WINDOWS.clear
  $SPRITES.clear
  map_scene
  SceneManager.call(scene)
  s = SceneManager.scene
  s.prepare(BonfireTeleport.destinations) if scene == Scene_BonfireTeleport
  s.start
  s
end

def press(scene, *keys)
  $keys = keys
  scene.update
  $keys = []
end

# A save somewhere in the middle of the game.
srand 3
(100..144).each { |i| $game_switches[i] = true }
RouteFinder::BONFIRES.first(12).each { |b| $game_switches[b[4]] = true }
$game_variables[34] = 2
ChestFinder::EVENTS.each { |m, (a, b)| (a + b).each { |e| $game_self_switches[[m, e, "A"]] = true if m < 35 && rand < 0.6 } }
$game_map.setup(27)
$game_player.moveto(37, 25)
RouteFinder.origin = [27, 37, 25]
[["Red Hood", "I wonder what kind of flowers grow this deep in the forest."], [nil, "The door is locked from the other side."],
 ["Fairy Leaf", "That way leads to the Sewers. Watch your step down there!"]].each { |name, text| MessageBacklog.add(:say, name, [text], "", 0) }
MessageBacklog.add(:choice, nil, ["I'll be careful."], "", 0)

{ 'mod_menu' => Scene_ModMenu, 'item_giver' => Scene_ItemGiver, 'soul_editor' => Scene_SoulEditor, 'bonfire_teleport' => Scene_BonfireTeleport,
  'quest_tracker' => Scene_QuestTracker, 'fairy_tale_tracker' => Scene_FairyTaleTracker, 'boss_tracker' => Scene_BossTracker, 'ending_tracker' => Scene_EndingTracker,
  'chest_finder' => Scene_ChestFinder, 'route_finder' => Scene_RouteFinder, 'message_backlog' => Scene_MessageBacklog }.each do |name, scene|
  open_scene(scene)
  save(name)
end

s = open_scene(Scene_WorldMap)
s.update until s.instance_variable_get(:@sprites).size == WorldMap.shown.size
save('world_map')
if Dir[File.join(GFX, 'Tilesets', '*')].any?
  press(s, :C)
  s.update until s.instance_variable_get(:@painter).done?
  s.update
  close, a = s.instance_variable_get(:@close), s.area
  save('world_map_close', [27, close.x, close.y, close.bitmap.width * close.zoom_x, close.bitmap.height * close.zoom_y, a.left, a.top, a.width, a.height], [close])
end

$WINDOWS.clear
$SPRITES.clear
map_scene
$game_map.interpreter.clear
RouteFinder.guide = [:zone, "Sewers"]
[RouteGuide, ExitLabelSprites, ChestMarks].each { |k| o = k.new; 20.times { o.update } }
m = $game_map
save('on_the_map', [27, -m.display_x * 32, -m.display_y * 32, m.width * 32, m.height * 32, 0, 0, m.width, m.height])
