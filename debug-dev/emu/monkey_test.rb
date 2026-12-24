# Random keys on every screen the mods add, with a stand-in as strict as the
# real engine: using something that was disposed, or a picture with no size,
# is an error. Afterwards nothing may be left behind (pictures, sprites and
# windows the game would keep in memory).
#
#   ruby monkey_test.rb              BS_SEED=7 ruby monkey_test.rb   (other keys)
require_relative 'harness'
SEED = (ENV['BS_SEED'] || 1).to_i
srand SEED
module Strict
  BITMAP = [:clear, :fill_rect, :gradient_fill_rect, :blt, :stretch_blt, :draw_text, :text_size, :width, :height, :rect, :clear_rect]
  SPRITE = [:bitmap=, :x=, :y=, :z=, :visible=, :opacity=, :zoom_x=, :zoom_y=, :src_rect=, :update]
  WINDOW = [:x=, :y=, :z=, :width=, :height=, :contents, :visible=, :active=, :oy=, :update]
end
{ Bitmap => Strict::BITMAP, Sprite => Strict::SPRITE, Window => Strict::WINDOW }.each do |klass, names|
  names.each do |n|
    next unless klass.method_defined?(n)
    old = klass.instance_method(n)
    klass.send(:define_method, n) do |*a, &b|
      raise "disposed #{self.class}: #{n}" if disposed?
      raise "#{self.class}##{n} got nil" if a.include?(nil) && n != :bitmap=
      a.each { |v| raise "#{self.class}##{n}: a disposed picture" if v.is_a?(Bitmap) && v.disposed? }
      a.each { |v| raise "#{self.class}##{n}: #{v}" if v.is_a?(Float) && (v.nan? || v.infinite?) }
      old.bind(self).call(*a, &b)
    end
  end
end
class Bitmap
  alias strict_init initialize
  def initialize(a, b = nil)
    raise "a picture of #{a}x#{b}" if a.is_a?(Numeric) && (a < 1 || b < 1)
    strict_init(a, b)
    $MADE << self if $MADE
  end
end
class Window
  alias strict_dispose dispose
  def dispose; c = @contents; strict_dispose; c.dispose if c && !c.disposed? && c.width > 0 rescue nil; end
end

# Keys as the engine has them: trigger only in the frame a key goes down,
# repeat then too and again after 23 frames, press for as long as it's held.
class << Input
  alias monkey_update update
  def update
    @held ||= {}
    now = $HELD || []
    @held.keys.each { |k| @held.delete(k) unless now.include?(k) }
    now.each { |k| @held[k] = (@held[k] || -1) + 1 }
    monkey_update
  end
  def trigger?(k); (@held ||= {})[k] == 0; end
  def press?(k);   !(@held ||= {})[k].nil?; end
  def repeat?(k);  n = (@held ||= {})[k]; !n.nil? && (n == 0 || (n >= 23 && (n - 23) % 6 == 0)); end
end

SCREENS = [Scene_ModMenu, Scene_QuestTracker, Scene_FairyTaleTracker, Scene_BossTracker, Scene_EndingTracker, Scene_ChestFinder,
           Scene_RouteFinder, Scene_WorldMap, Scene_MessageBacklog, Scene_ItemGiver, Scene_SoulEditor, Scene_BonfireTeleport]
KEYS  = [:UP, :DOWN, :DOWN, :LEFT, :RIGHT, :L, :R, :A, :C, :C, :B]
TYPED = (0x30..0x39).to_a + (0x60..0x69).to_a + [0x08, 0x2E]

BANNERS = [GodModeBanner, OneHitKillBanner, StealthBanner, QuestBanner]
def play(klass, frames)
  map_scene
  $MADE = []; sp = $SPRITES.size; wi = $WINDOWS.size
  SceneManager.call(klass)
  first = scene = SceneManager.scene
  scene.prepare(BonfireTeleport.destinations) if klass == Scene_BonfireTeleport
  scene.start
  n = 0; $HELD = []
  frames.times do
    n += 1
    $KEYS_DOWN = rand(3) == 0 ? [TYPED.sample] : []
    $HELD = rand(3) == 0 ? [] : [(n < frames / 2 ? KEYS - [:B] : KEYS).sample] if rand(3) == 0 || ($HELD & [:B, :C]).any?
    scene.update      # reads the keys itself
    break if SceneManager.scene != first
  end
  $KEYS_DOWN = []; $HELD = []; Input.update
  scene.terminate
  windows = $WINDOWS[wi..-1].reject { |w| w.disposed? }
  sprites = $SPRITES[sp..-1].reject { |s| s.disposed? || BANNERS.any? { |b| b.instance_variable_get(:@sprite).equal?(s) } }   # one each, kept for next time
  $MADE = nil
  [n, windows, sprites]
end

class Scene_MenuBase; def create_background; end; def dispose_background; end; def perform_transition; end; end
class Scene_Base;     def perform_transition; end; end
def some_progress
  $game_switches.instance_variable_set(:@data, Array.new(600) { rand(3) == 0 }); $game_switches[22] = false
  1.upto(100) { |i| $game_variables[i] = rand(12) }
  $game_variables[60] = rand(10)   # the difficulty stage, 0 to 9
  $game_party.gain_gold(rand(90_000)) 
  5.times { $game_party.gain_item($data_items[rand(300) + 1], 1) rescue nil }
  MessageBacklog.log.clear
  rand(40).times { |i| MessageBacklog.add([:say, :say, :choice].sample, [nil, "Leaf"].sample, ["Word " * (1 + rand(40))] * (1 + rand(3)), ["", "ri-hu"].sample, rand(8)) }
end
SCREENS.each do |klass|
  problem = nil; closed = 0; left = []
  25.times do |round|
    some_progress
    m, x, y = [[10, 10, 19], [27, 37, 25], [48, 20, 33], [71, 8, 43], [93, 14, 20]].sample
    $game_map.setup(m); $game_player.moveto(x, y); RouteFinder.origin = nil
    begin
      n, w, s = play(klass, 120)
      closed += 1 if n < 120
      left += w.map { |o| o.class.name } + s.map { |o| o.class.name }
    rescue StandardError => e
      problem ||= "#{e.class}: #{e.message} (#{(e.backtrace.reject { |l| l =~ /monkey_test/ }[0, 2]).join(' < ')})"
    end
  end
  check "#{klass}: 25 rounds of random keys, closed in #{closed}#{problem ? ': ' + problem : ''}", problem.nil?
  check "  and nothing left behind#{left.empty? ? '' : ': ' + left.uniq.join(', ')}", left.empty?
end

# What the mods draw on the map, on every map of the game.
problem = nil; sp = $SPRITES.size
Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].map { |f| f[/\d+(?=\.)/].to_i }.sort.each do |m|
  begin
    $game_map.setup(m); some_progress; map_scene
    list = [ChestMarks.new, RouteGuide.new, ExitLabelSprites.new]
    RouteFinder.guide = [[:zone, RouteFinder::ZONES.sample[0]], [:f, rand(RouteFinder::BONFIRES.size)], [:b, rand(RouteFinder::BOSSES.size)]].sample
    6.times do
      $game_player.moveto(rand($game_map.width), rand($game_map.height)); RouteFinder.origin = nil
      33.times { list.each { |o| o.update } }
    end
    list.each { |o| o.respond_to?(:dispose) ? o.dispose : o.clear }
  rescue StandardError => e
    problem ||= "map #{m}: #{e.class}: #{e.message} (#{e.backtrace[0, 2].join(' < ')})"
  end
end
left = $SPRITES[sp..-1].reject { |s| s.disposed? }
check "marks, arrow and labels on every map#{problem ? ': ' + problem : ''}", problem.nil?
check "  and nothing left behind (#{left.size})", left.empty?
# Number pad 0 is also Esc to the game, and 2, 4, 6 and 8 are arrows.
map_scene; SceneManager.call(Scene_SoulEditor); s = SceneManager.scene; s.start
s.instance_variable_get(:@command).deactivate; s.on_command
w = s.instance_variable_get(:@amount); w.openness = 255
[[0x61, nil], [0x60, :B], [0x62, :DOWN], [0x68, :UP], [0x64, :LEFT]].each do |vk, sym|
  $KEYS_DOWN = [vk]; $HELD = [sym].compact
  30.times { s.update }      # held for half a second
  $KEYS_DOWN = []; $HELD = []; s.update
end
check "Soul Editor: the number pad types 10284 (#{w.number}) and 0 doesn't close it", w.number == 10_284 && w.active
$HELD = [:B]; s.update; $HELD = []; Input.update
check "  and Esc still does", !w.active
s.terminate
map_scene; SceneManager.call(Scene_MessageBacklog); s = SceneManager.scene; s.start
ModMenu.hotkeys = true   # the random keys may have switched them off
$KEYS_DOWN = [MessageBacklog::OPEN_KEY]; s.update; $KEYS_DOWN = []; Input.update
check "Message Backlog opened from the Mod Menu: L closes it, as it says", !SceneManager.scene.equal?(s)
# World Map: an area opened up close while its small picture is being drawn.
WorldMap.pictures.values.each { |b| b.dispose }; WorldMap.pictures
$game_map.setup(27); $game_player.moveto(37, 25)
sp = $SPRITES.size; map_scene; SceneManager.call(Scene_WorldMap); s = SceneManager.scene; s.start
class << s; def half_done; id = @picked; @making = [id, SmallPicture.new(area(id))]; end; end
s.half_done; s.open_area; s.close_area; s.redraw
400.times { s.update }
s.terminate
left = $SPRITES[sp..-1].reject { |x| x.disposed? }.size
check "World Map: no picture stays on the screen after closing it (#{left})", left == 0
finish
