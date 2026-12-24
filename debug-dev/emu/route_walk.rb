# For the route tests: walking the routes Route Finder gives. Not a test itself.
R = RouteFinder
NAMES = Hash[Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].map { |f| [f[/\d+(?=\.)/].to_i, load_data(f).display_name] }]
STARTS = R::BONFIRES.map { |b| b[1, 3] }
# Four places you can only leave by bonfire.
ONE_WAY = ["Tainted Bog", "Finished Tea Party", "Entrance into Darkness", "Black Court"]

def goto(spot)
  $game_map.setup(spot[0]); $game_player.moveto(spot[1], spot[2]); R.origin = spot
end

# Every door in the game open.
def open_everything
  [38, 108, 386, 493, 46, 53, 564, 60, 170, 16, 438].each { |i| $game_switches[i] = true }
  $game_variables[34] = 4; $game_variables[40] = 6; [47, 52].each { |i| $game_party.gain_item($data_items[i], 1) }
  R::EXITS.each { |e| e[3].each { |cs, _| cs.each { |c| $game_self_switches[[e[0], c[1], c[2]]] = true if c[0] == :self } } if e[2] == :pages }
end

# Walk: only through exits that can really be walked to on that map.
$walked = {}
def walkable?(i)
  hot = R::EXITS[i][1]
  start = [$game_player.x, $game_player.y]
  seen = ($walked[[$game_map.map_id, start]] ||= flood(start))
  hot.any? { |x, y| seen[x + y * $game_map.width] }
end
# Tiles are numbers here (x + y * width): a big map has 44,000 of them, and
# making a pair for each took longer than the walk itself.
def flood(start)
  map, w = $game_map, $game_map.width
  exits = {}; R::EXITS.each { |e| e[1].each { |x, y| exits[x + y * w] = true } if e[0] == map.map_id }
  boat  = [1, 10, 85, 86].include?(map.map_id)
  asked = {}      # both sides of every step are looked at, from both sides
  free  = lambda { |x, y, d| k = (x + y * w) * 10 + d; asked.key?(k) ? asked[k] : asked[k] = map.passable?(x, y, d) }
  seen  = { start[0] + start[1] * w => true }; todo = [start[0] + start[1] * w]
  todo.each do |at|     # grows while it runs
    y, x = at.divmod(w)
    [2, 4, 6, 8].each do |d|
      nx, ny = map.round_x_with_direction(x, d), map.round_y_with_direction(y, d)
      next unless map.valid?(nx, ny)
      n = nx + ny * w
      next if seen[n]
      ok = (free[x, y, d] && free[nx, ny, 10 - d]) ||
           (boat && (map.boat_passable?(x, y) || free[x, y, d]) && (map.boat_passable?(nx, ny) || free[nx, ny, d]))
      if ok then seen[n] = true; todo << n
      elsif exits[n] then seen[n] = true   # a door: touched, not walked through
      end
    end
  end
  seen
end
# Follows the routes from all these spots to all these targets; gives
# [spot, target, number of exits or what went wrong]. What to do next only
# depends on where you are and where you're going, so ways that come together
# are walked once from there, and each map is set up once per spot.
def follow_all(spots, targets)
  after = {}      # [spot, target] => the next spot, or how it ended
  todo  = {}
  spots.each { |s| todo[s] = targets.dup }
  until todo.empty?
    spot, list = todo.shift
    goto(spot)
    list.each do |t|
      next if after[[spot, t]]
      to = after[[spot, t]] = next_step(t)
      (todo[to] ||= []) << t if to.is_a?(Array) && !after[[to, t]]
    end
  end
  spots.product(targets).map do |s, t|
    been, at = {}, s
    been[at] = true while (at = after[[at, t]]).is_a?(Array) && !been[at] && at != s
    [s, t, at.is_a?(Array) ? "goes in circles" : at == :here ? been.size : at]
  end
end
def next_step(t)
  return :here if R.here?(t)
  kind, path, _ = R.route(t)
  return kind unless kind == :open
  return "can't walk to the exit on M#{$game_map.map_id}" unless walkable?(path[0]) || [75, 79, 72, 82, 81].include?($game_map.map_id)
  R.leads_to(path[0])
end
