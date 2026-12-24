# Chest Finder: the built-in list against every chest and pickup in the
# game's maps, and what the game's own events do when you take them.
require_relative '../config'
ARGV.replace([Cfg.mod('ChestFinder')]) if ARGV.empty?
require_relative 'harness'
$OWN_MAPS = true   # a screen flash in one of the events fades its colour in the map itself
F = ChestFinder
SKIP = [29, 112, 120]   # debug map, scene rooms
TEST_PICKUP = [10, 37]    # the developers' own, out of reach
found = []; fights = []
maps = {}
Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].sort.each do |f|
  id = f[/\d+(?=\.)/].to_i
  next if SKIP.include?(id)
  maps[id] = load_data(f)
  maps[id].events.each do |i, ev|
    ev.pages.each do |pg|
      next unless %w[!Flame !Chest].include?(pg.graphic.character_name) && pg.trigger == 0
      give  = pg.list.any? { |c| ([126, 127, 128].include?(c.code) && c.parameters[1] == 0) || (c.code == 125 && c.parameters[0] == 0) }
      fight = pg.list.any? { |c| c.code == 301 }
      once  = pg.list.any? { |c| c.code == 123 } || pg.list.any? { |c| c.code == 121 && c.parameters[0] == 34 }
      next unless (give || fight) && once
      found << [id, i]; fights << [id, i] if fight
    end
  end
end
listed = F::EVENTS.map { |m, (a, b)| (a + b).map { |e| [m, e] } }.flatten(1)
check "every chest and pickup is listed (#{listed.size})", found.uniq - listed == [TEST_PICKUP]
check "nothing else is", (listed - found).empty? && listed.uniq.size == listed.size
check "the Mimics are the right four", F::MIMICS.sort == fights.uniq.sort
bad = listed.select { |m, e| F.chest?(m, e) != maps[m].events[e].pages.any? { |p| p.graphic.character_name == '!Chest' } }
check "chests and pickups are told apart", bad.empty?
zoned = F::ZONES.map { |_, ms| ms }.flatten
check "each map is in one zone", zoned.uniq.size == zoned.size && zoned.all? { |m| F::EVENTS[m] }
check "only one-way maps are left out", (F::EVENTS.keys - zoned).sort == [98, 99, 103]

# The page the game shows must agree with the mod in every story state.
srand 5
bad = []
12.times do |n|
  $game_self_switches.instance_variable_set(:@data, {}); $game_party.lose_item($data_items[181], 99)
  F::SPECIAL.each { |k, pages| pages.each { |cs, _| cs.each { |c|
    on = n > 0 && rand < 0.5
    case c[0]
    when :sw   then $game_switches[c[1]] = on
    when :var  then $game_variables[c[1]] = on ? c[2] : 0
    when :self then $game_self_switches[[k[0], k[1], c[1]]] = on
    when :item then $game_party.gain_item($data_items[c[1]], 1) if on
    end } } }
  F::SPECIAL.keys.map(&:first).uniq.each do |m|
    $game_map.setup(m)
    F.all_on(m).each do |e|
      pg = $game_map.events[e].instance_variable_get(:@page)
      real = !pg.nil? && %w[!Flame !Chest].include?(pg.graphic.character_name) && pg.list.any? { |c| [126, 127, 128, 125, 301].include?(c.code) }
      bad << [m, e] if real != (F.state(m, e) == :left)
    end
  end
end
check "agrees with the pages the game shows#{bad.empty? ? '' : ": #{bad.uniq.inspect}"}", bad.empty?

# Take everything, with the game's own events.
$game_self_switches.instance_variable_set(:@data, {})
$game_party.lose_item($data_items[181], 99)
(1..600).each { |i| $game_switches[i] = false }; $game_variables[65] = 0
total = F.zones.inject(0) { |s, z| s + z.left }
bad = []
F::EVENTS.keys.each do |m|
  $game_map.setup(m)
  (F.left_on(m) - F::MIMICS.select { |a, _| a == m }.map(&:last)).each do |e|
    next unless F.state(m, e) == :left   # one of the two at the beach takes both
    ok = play_event($game_map.events[e].list, e)
    bad << [m, e] unless ok && F.state(m, e) == :done
  end
end
check "taking each of the #{total} with the game's own event ticks it off#{bad.empty? ? '' : ": #{bad.inspect}"}", bad.empty?
z = F.zones
check "then only the Mimics are left", z.inject(0) { |s, x| s + x.left } == 4 && z.find { |x| x.name == "Helsa Desert" }.chests == 1

# On the map
$game_self_switches.instance_variable_set(:@data, {})
$game_map.setup(27); $game_map.interpreter.clear
ev = $game_map.events[F.left_on(27)[0]]
$game_player.moveto(ev.x - 2, ev.y + 1); $game_map.update
marks = ChestMarks.new; marks.update
n = marks.instance_variable_get(:@arrows).count(&:visible)
on = F.left_on(27).map { |i| $game_map.events[i] }.count { |e| e.screen_x.between?(-16, 656) && e.screen_y.between?(16, 512) }
check "an arrow for each one on the screen (#{n})", n == on && n > 0
check "the counter counts them", marks.counter_text == "Items left: 18   nearest 2 right, 1 up"
$game_message.add("x"); marks.update
check "hidden while someone talks", marks.instance_variable_get(:@arrows).none?(&:visible) && !marks.instance_variable_get(:@counter).visible
$game_message.clear
F.left_on(27).each { |i| $game_self_switches[[27, i, "A"]] = true }
ChestMarks::RECHECK.times { marks.update }
check "says so when a map is finished", marks.counter_text == "All items found here"
ChestMarks::ALL_DONE.times { marks.update }
check "and then goes away", marks.counter_text == ""
$game_map.setup(49); $game_player.moveto(1, 122); m2 = ChestMarks.new; m2.update
check "loops around the desert's edge", m2.wrap(160, 200, true) == -40 && m2.wrap(-160, 200, true) == 40
longest = "Items left: 99   nearest 199 right, 199 down"
b = Bitmap.new(1, 1); b.font.size = 20
check "the counter has room for its longest text", b.text_size(longest).width + 16 <= ChestMarks::WIDTH
finish
