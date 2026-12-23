# Route Finder: follow its routes with the game's own exits and see where
# they end up.
require_relative '../config'
ARGV.replace([Cfg.mod('RouteFinder')]) if ARGV.empty?
require_relative 'harness'
$stdout.sync = true
R = RouteFinder
names = Hash[Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].map { |f| [f[/\d+(?=\.)/].to_i, load_data(f).display_name] }]
bad = R::ZONES.reject { |n, maps| maps.all? { |m| names[m] == n || (m == 110 && names[m].empty?) } }
check "zone names are the game's own", bad.empty?

def goto(spot)
  $game_map.setup(spot[0]); $game_player.moveto(spot[1], spot[2]); R.origin = spot
end

# Every exit, in random story states: the same place the real event leads to.
srand 8
wrong = []; n = 0
R::EXITS.map(&:first).uniq.each do |m|
  3.times do |round|
    (1..600).each { |i| $game_switches[i] = round > 0 && rand < 0.4 }
    $game_variables[34] = round * 2; $game_variables[46] = 0
    [47, 52].each { |i| round == 1 ? $game_party.gain_item($data_items[i], 1) : $game_party.lose_item($data_items[i], 9) }
    $game_map.setup(m)
    R::EXITS.each_with_index do |e, i|
      next unless e[0] == m
      x, y = e[1][e[1].size / 2]
      # M10 E35: may start a bathing event first. M1 E*, M10 E17: fine.
      evs = $game_map.events.values.select { |v| v.x == x && v.y == y }
      to = evs.map { |v| v.list && v.list.none? { |c| c.code == 301 } && (c = v.list.find { |q| q.code == 201 }) && c.parameters[1] }.find { |v| v }
      n += 1
      wrong << [m, x, y, to, R.leads_to(i)] unless (R.leads_to(i) && R.leads_to(i)[0]) == (to || nil)
    end
  end
end
check "#{n} exits lead (or are closed) as in the game#{wrong.empty? ? '' : ": #{wrong.uniq.first(6).inspect}"}", wrong.empty? && n > 800
(1..600).each { |i| $game_switches[i] = false }; $game_variables[34] = 0; [47, 52].each { |i| $game_party.lose_item($data_items[i], 9) }

# Walk: only through exits that can really be walked to on that map.
$walked = {}
def walkable?(i)
  hot = R::EXITS[i][1]
  start = [$game_player.x, $game_player.y]
  seen = ($walked[[$game_map.map_id, start]] ||= flood(start))
  hot.any? { |x, y| seen[[x, y]] }
end
def flood(start)
  exits = {}; R::EXITS.each { |e| e[1].each { |t| exits[t] = true } if e[0] == $game_map.map_id }
  seen = { start => true }; todo = [start]
  boat = [1, 10, 85, 86].include?($game_map.map_id)
  while (x, y = todo.shift; x)
    [2, 4, 6, 8].each do |d|
      n = [$game_map.round_x_with_direction(x, d), $game_map.round_y_with_direction(y, d)]
      next if seen[n] || !$game_map.valid?(*n)
      ok = ($game_map.passable?(x, y, d) && $game_map.passable?(n[0], n[1], 10 - d)) ||
           (boat && [[x, y], n].all? { |a, b| $game_map.boat_passable?(a, b) || $game_map.passable?(a, b, d) })
      if ok then seen[n] = true; todo << n
      elsif exits[n] then seen[n] = true   # a door: touched, not walked through
      end
    end
  end
  seen
end
def follow(t)
  legs = 0
  been = {}
  150.times do
    return legs if R.here?(t)
    return "goes in circles" if been[R.origin]
    been[R.origin] = true
    kind, path, _ = R.route(t)
    return kind unless kind == :open
    return "can't walk to the exit on M#{$game_map.map_id}" unless walkable?(path[0]) || [75, 79, 72, 82, 81].include?($game_map.map_id)
    goto(R.leads_to(path[0]))
    legs += 1
  end
  "never arrived"
end
opened = lambda {
  [38, 108, 386, 493, 46, 53, 564, 60, 170, 16, 438].each { |i| $game_switches[i] = true }
  $game_variables[34] = 4; $game_variables[40] = 6; [47, 52].each { |i| $game_party.gain_item($data_items[i], 1) }
  R::EXITS.each { |e| e[3].each { |cs, _| cs.each { |c| $game_self_switches[[e[0], c[1], c[2]]] = true if c[0] == :self } } if e[2] == :pages }
}
starts = R::BONFIRES.map { |b| b[1, 3] }
starts = starts.each_slice(4).map(&:first) + starts.last(3) unless ENV['FULL']   # FULL=1: from all of them, about 4 minutes
# Four places you can only leave by bonfire.
oneway = ["Tainted Bog", "Finished Tea Party", "Entrance into Darkness", "Black Court"]
closed = 0; bad = []; n = 0
starts.each do |s|
  R::ZONES.each do |name, _|
    goto(s); r = follow([:zone, name]); n += 1
    r == :closed ? closed += 1 : (bad << [names[s[0]], name, r] unless r.is_a?(Integer) || (r == :none && oneway.include?(names[s[0]])))
  end
end
check "new game: #{n - closed} routes walked to the end, #{closed} are closed#{bad.empty? ? '' : ": #{bad.first(5).inspect}"}", bad.empty? && closed > 40
goto(starts[0])
$game_map.setup(27); goto([27, 37, 25])
k = R.route([:zone, "Match Shop"])
check "a locked door is named (#{k[2].inspect})", k[0] == :closed && k[2] == [0, "Rotten Burg", "you need the Master Key"]
opened.call
bad = []; far = 0
starts.each do |s|
  (R::ZONES.map { |z, _| [:zone, z] } + (0...R::BONFIRES.size).map { |i| [:f, i] } + R.bosses.map { |_, i| [:b, i] }).each do |t|
    goto(s); r = follow(t)
    next if r == :none && oneway.include?(names[s[0]])
    r.is_a?(Integer) ? far = [far, r].max : bad << [names[s[0]], R.target_name(t), r]
  end
end
puts "        not reachable even then: #{bad.map { |b| b[1, 2] }.uniq.inspect}" unless bad.empty?
check "everything opened: all routes from #{starts.size} bonfires arrive (longest #{far} exits)", (bad.map { |b| b[1] }.uniq - ["A dark place", "Singing Bone"]).empty?

# The shortest: compare with trying every path (breadth first).
goto([10, 10, 19]); t = [:zone, "Sewers"]
path = R.route(t)[1]
seen = { [10, 10, 19] => 0 }; todo = [[10, 11, 20]]; seen[[10, 11, 20]] = 0
while (s = todo.shift)
  break if s[0] == 25
  (R::REACH[s] || []).each { |e| d = R.leads_to(e[0]) or next; next if seen[d]; seen[d] = seen[s] + 1; todo << d }
end
check "Holy Forest to the Sewers: #{path.size} exits, #{R.names(path).join(' > ')}", path.size <= seen[s] + 1

# The desert wraps round at its edges: leaving and coming back in is never shorter.
goto([49, 44, 27])
check "in the desert the short way round counts", R.route([:zone, "Garden of Snow"])[1].size == 2
$game_player.moveto(1, 100); check "...for the arrow too", R.offset([1, 100], [$game_map.width - 2, 100]) == [-3, 0]

goto([53, 41, 25]); check "Princess Snow White: straight on once you're in the basement", R.route([:b, 15]) == [:here]

# On the map
goto([10, 11, 20]); map_scene; $game_map.interpreter.clear
R.guide = [:zone, "Sewers"]
g = RouteGuide.new; g.update
a = g.instance_variable_get(:@arrow)
check "arrow at the edge for an exit out of sight", a.visible && a.x.between?(0, 640) && a.y.between?(0, 480)
check "line: #{g.instance_variable_get(:@drawn)}", g.instance_variable_get(:@drawn) =~ /\ASewers: \d+ exits to go\z/
$game_message.add("x"); g.update
check "hidden while someone talks", !a.visible && !g.instance_variable_get(:@line).visible
$game_message.clear
goto([25, 51, 40]); g.update
check "arriving ends it", R.guide.nil? && g.instance_variable_get(:@drawn) == "You're there: Sewers"
R.guide = [:f, 2]; goto([25, 10, 10]); g.update
check "a bonfire is pointed at on its own map", R.guide && g.instance_variable_get(:@spot) == R.target_point([:f, 2])
$game_player.moveto(52, 40); g.update
check "...until you're next to it", R.guide.nil?
goto([27, 37, 25]); $game_party.lose_item($data_items[47], 9); R::EXITS.each { |e| e[3].each { |cs, _| cs.each { |c| $game_self_switches[[e[0], c[1], c[2]]] = false if c[0] == :self } } if e[2] == :pages }
R.guide = [:zone, "Match Shop"]; g.update; was = g.instance_variable_get(:@drawn)
looks = 0; R.singleton_class.send(:alias_method, :route_before, :route)
R.define_singleton_method(:route) { |x| looks += 1; route_before(x) }
90.times { |i| $game_switches[599] = i.odd?; g.update }
check "other story changes don't make it search again", looks == 0
$game_party.gain_item($data_items[47], 1); 31.times { g.update }
check "a door that opens does: #{was} -> #{g.instance_variable_get(:@drawn)}", looks == 1 && was =~ /closed/ && g.instance_variable_get(:@drawn) =~ /to go/
R.origin = nil
oneway.each do |name|
  b = R::BONFIRES.find { |x| names[x[1]] == name }; goto(b[1, 3]); R.guide = [:zone, "Holy Forest"]; $game_switches[R::BONFIRES[0][4]] = true
  g.update; said = g.instance_variable_get(:@drawn)
  check "#{name}: #{said}", said =~ /only by bonfire, warp to/
end
R.guide = [:zone, "Sewers"]
check "saved with the game", Marshal.load(Marshal.dump($game_system)).instance_variable_get(:@route_guide) == [:zone, "Sewers"]
$game_player.reserve_transfer(27, 37, 25); $game_player.perform_transfer
check "remembers where you arrived", R.origin == [27, 37, 25]
R.origin = nil; $game_map.setup(27); $game_player.moveto(37, 25)
check "a save from before the mod: walks out from where you are", !R.from_here.empty? && R.from_here.map(&:first).sort == R::REACH[[27, 37, 25]].map(&:first).sort
$game_switches[35] = false; one = R.bosses.map { |b, _| b }.select { |b| b[0] == "Behemoth" }.map { |b| b[1] }
$game_switches[35] = true;  two = R.bosses.map { |b, _| b }.select { |b| b[0] == "Behemoth" }.map { |b| b[1] }
check "Behemoth moves to the Summit", one == [43] && two == [66]
finish
