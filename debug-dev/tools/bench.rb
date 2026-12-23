# How much time do the mods take? Runs what they do every frame on all maps,
# opens every screen, and redraws the HP bars of every fight.
#
#   ruby tools/bench.rb
#
# At 60 frames a second the game has 16.7 ms per frame. This runs on your
# newer Ruby without drawing anything for real, so expect the game to be a
# few times slower. "Objects" is how much is thrown away again: a lot of it
# every frame makes the game stutter.
require_relative '../config'
ARGV.replace([])
require_relative '../emu/harness'

DRAWS = Hash.new(0)
class Bitmap
  %w[fill_rect gradient_fill_rect blt stretch_blt draw_text text_size].each do |name|
    before = instance_method(name)
    define_method(name) { |*args| DRAWS[name] += 1; before.bind(self).call(*args) }
  end
end

class Timer
  def initialize; @n, @sum, @max, @objects, @draws = 0, 0.0, 0.0, 0, 0; end

  def run
    objects, draws = GC.stat(:total_allocated_objects), DRAWS.values.inject(0, :+)
    start  = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    result = yield
    time   = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start
    @n   += 1
    @sum += time
    @max  = time if time > @max
    @objects += GC.stat(:total_allocated_objects) - objects
    @draws   += DRAWS.values.inject(0, :+) - draws
    result
  end

  def show(name)
    puts "%-42s %8.3f ms  slowest %7.2f ms  %7d objects  %6.1f drawing calls" % [name, @sum / @n * 1000, @max * 1000, @objects / @n, @draws.to_f / @n] if @n > 0
  end
end

$keys = []
class << Input
  def trigger?(k); $keys.include?(k); end
  def repeat?(k);  $keys.include?(k); end
  def press?(k);   false;             end
end
srand 1
BonfireTeleport::BONFIRE_SWITCHES.each { |s| $game_switches[s] = true } if defined?(BonfireTeleport::BONFIRE_SWITCHES)
RouteFinder::BONFIRES.each { |b| $game_switches[b[4]] = true }

puts "", "Every frame on the map (average, on #{RouteFinder::REACH.keys.map(&:first).uniq.size} maps)"
RouteFinder.guide = [:zone, "Holy Forest"]
overlays = { "Route Finder arrow" => RouteGuide.new, "Exit Labels" => ExitLabelSprites.new, "Chest Finder arrows" => ChestMarks.new }
times = Hash.new { |h, k| h[k] = Timer.new }
map_scene
RouteFinder::REACH.keys.group_by(&:first).each do |map, spots|
  $game_map.setup(map)
  $game_map.interpreter.clear
  $game_player.moveto(*spots[0][1, 2])
  RouteFinder.origin = spots[0]
  90.times do |frame|
    if frame % 16 == 0   # a step
      $game_player.moveto([[$game_player.x + rand(3) - 1, 0].max, $game_map.width - 1].min, [[$game_player.y + rand(3) - 1, 0].max, $game_map.height - 1].min)
    end
    times["(the game's own map and events)"].run { $game_map.update(false) }
    overlays.each { |name, o| times[name].run { o.update } }
    times["Quest Tracker warnings, twice a second"].run { QuestTracker.check_alerts } if frame % 30 == 0
    times["Hotkeys of all mods"].run { Input.update }
  end
end
times.each { |name, t| t.show(name) }

puts "", "Screens"
$game_map.setup(27)
$game_player.moveto(37, 25)
RouteFinder.origin = [27, 37, 25]
300.times { |i| MessageBacklog.add(:say, "Alice", ["Line #{i} of something that somebody said."] * 3, "", 0) }
[Scene_ModMenu, Scene_ItemGiver, Scene_SoulEditor, Scene_BonfireTeleport, Scene_QuestTracker, Scene_FairyTaleTracker, Scene_BossTracker,
 Scene_EndingTracker, Scene_ChestFinder, Scene_RouteFinder, Scene_WorldMap, Scene_MessageBacklog].each do |scene|
  map_scene
  SceneManager.call(scene)
  s = SceneManager.scene
  s.prepare(BonfireTeleport.destinations) if scene == Scene_BonfireTeleport
  open, idle, move = Timer.new, Timer.new, Timer.new
  open.run { s.start }
  60.times { idle.run { s.update } }
  60.times do |i|
    $keys = [scene == Scene_WorldMap ? [:DOWN, :RIGHT, :DOWN, :UP][i % 4] : scene == Scene_MessageBacklog ? :UP : :DOWN]
    move.run { s.update }
  end
  $keys = []
  name = scene.name.sub('Scene_', '')
  open.show("#{name}: opening")
  idle.show("#{name}: first 60 frames")
  move.show("#{name}: moving the cursor")
end

if Dir[File.join(GFX, 'Tilesets', '*')].any?
  [[27, "Rotten Burg"], [49, "Helsa Desert, the biggest"]].each do |id, name|
    paint, area = Timer.new, AreaPainter.new(id, WorldMap.areas[id])
    paint.run { area.update } until area.done?
    paint.show("WorldMap: drawing #{name}")
  end
end

puts "", "Battles"
bars = Timer.new
spot = Struct.new(:x, :y, :height, :battler)
$data_troops.compact.each do |t|
  next if t.members.empty?
  $game_troop.setup(t.id)
  sprite = Sprite_EnemyStatus.new(nil, $game_troop.members.map { |e| spot.new(e.screen_x, e.screen_y, 100, e) })
  bars.run { sprite.draw_status }
end
bars.show("Enemy HP Display: drawing all bars")
