# Works out which exits, bonfires and bosses you can walk to from every spot
# you can arrive at, by walking the maps with the game's own rules.
# Needs maps.json (export_maps.rb).
#
#   ruby tools/gen_routes.rb      -> work\gen\route.json, for gen_tables.py
#
# Also which chests and pickups you can't walk to from where, for ChestFinder.rb
# (compared, or put there with --write).
require_relative '../config'
require_relative 'tables'
ARGV.replace(%w[ExitLabels BonfireTeleport BossTracker ChestFinder].map { |m| Cfg.mod(m) })
require_relative '../emu/harness'
GEN = File.join(Cfg::ROOT, 'work', 'gen')

# Maps nobody walks through: tests, cutscenes, endings.
SKIP = [29, 112, 120, 7, 44, 58, 59, 61, 97, 98, 99, 100, 121, 122, 123, 124, 125, 126, 139, 140, 141, 145]
NOT_EXITS = [[22, 5], [22, 19], [10, 25]]   # events that only look like exits
BOAT_MAPS = [1, 10, 85, 86]

# Ways that open during the story: tiles with a region number, or one tile.
# GATE_PAGES says when, as event pages: [conditions, open?].
GATES = [[:reg, 1, 38], [:reg, 2, 108], [:reg, 3, 386], [:reg, 4, 493], [:tile, 75, 14, 69], [:tile, 81, 7, 2]]
GATE_PAGES = [38, 108, 386, 493, 53].map { |s| [[[], nil], [[[:sw, s]], 1]] } + [
  [[[], nil], [[[:var, 40, 4]], nil], [[[:sw, 60], [:var, 40, 2]], 1], [[[:sw, 170], [:var, 40, 2]], 1], [[[:var, 40, 6]], 1], [[[:sw, 170], [:sw, 60]], 1]],
]

maps = {}
Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].sort.each { |f| id = f[/\d+(?=\.)/].to_i; maps[id] = load_data(f) unless SKIP.include?(id) }

#--- Jumps and ladders: events that move you more than one tile
STEPS = { 1 => [0, 1], 2 => [-1, 0], 3 => [1, 0], 4 => [0, -1], 5 => [-1, 1], 6 => [1, 1], 7 => [-1, -1], 8 => [1, -1] }
jumps = Hash.new { |h, k| h[k] = [] }
maps.each do |id, map|
  map.events.each_value do |e|
    e.pages.each do |page|
      next unless [0, 1].include?(page.trigger)
      page.list.select { |c| c.code == 205 && c.parameters[0] == -1 }.each do |c|
        dx = dy = 0
        special = false
        c.parameters[1].list.each do |m|
          step = m.code == 14 ? m.parameters[0, 2] : STEPS[m.code] || [0, 0]
          dx += step[0]
          dy += step[1]
          special = true if [14, 37].include?(m.code)   # a jump, or walking through things
        end
        jumps[[id, e.x, e.y]] << [e.x + dx, e.y + dy] if special && dx.abs + dy.abs > 1
      end
    end
  end
end
jumps.default = nil

#--- Exits: tiles side by side that work the same are one exit
def page_info(map_id, event_id, page)
  c = page.condition
  conds = []
  conds << [:sw, c.switch1_id]                     if c.switch1_valid
  conds << [:sw, c.switch2_id]                     if c.switch2_valid
  conds << [:var, c.variable_id, c.variable_value] if c.variable_valid
  conds << [:self, event_id, c.self_switch_ch]     if c.self_switch_valid
  conds << [:item, c.item_id]                      if c.item_valid
  moves = page.list.select { |q| q.code == 201 && q.parameters[0] == 0 }
  moves = moves.reject { |q| q.parameters[1] == 10 } if [map_id, event_id] == [10, 35]   # may start a scene on its own map first
  plain = !moves.empty? && moves.map { |q| q.parameters[1] }.uniq.size == 1 && [0, 1].include?(page.trigger) && page.list.none? { |q| q.code == 301 }
  [conds, plain ? moves[0].parameters[1, 3] : nil]
end

# Two events are the same exit if they lead to the same map at the same time.
def same_exit?(a, b)
  (a[0][0] - b[0][0]).abs <= 1 && (a[0][1] - b[0][1]).abs <= 1 &&
    [a, b].map { |e| e[1].map { |conds, to| [conds.map { |c| c[0] == :self ? :self : c }, to && to[0]] } }.uniq.size == 1
end

exits = []   # [map, tiles, pages]
maps.each do |id, map|
  left = map.events.sort.reject { |i, _| NOT_EXITS.include?([id, i]) }.map { |i, e| [[e.x, e.y], e.pages.map { |p| page_info(id, i, p) }] }
  left = left.reject { |_, pages| pages.all? { |_, to| to.nil? } }
  until left.empty?
    group = [left.shift]
    group.each do |a|   # grows while it runs
      near = left.select { |b| same_exit?(b, a) }
      group.concat(near)
      left -= near
    end
    middle = group.sort_by { |tile, _| tile }[group.size / 2]
    exits << [id, group.map(&:first), middle[1]]
  end
end

# Some events only move you along their own map, later in the story. Until
# then (and after) their tiles are plain floor, so you walk over them.
floor = exits.each_index.select { |i| m, _, pages = exits[i]; pages.any? { |c, _| !c.empty? } && pages.map { |_, to| to && to[0] }.compact.uniq == [m] }
on_map = Hash.new { |h, k| h[k] = [] }
exits.each_with_index { |e, i| on_map[e[0]] << i unless floor.include?(i) }

#--- Bonfires, from the game's own warp list, and bosses
fires  = []
switch = nil
$data_common_events[8].list.each do |c|
  switch = c.parameters[1] if c.code == 111 && c.parameters[0] == 0
  next unless c.code == 126 && switch
  warp = BonfireTeleport.warp_commands(c.parameters[0])
  move = warp && warp.find { |q| q.code == 201 }
  fires << move.parameters[1, 3] + [$data_items[c.parameters[0]].name, switch] if move && maps[move.parameters[1]]
  switch = nil
end
bosses = []
JSON.parse(File.read(File.join(GEN, 'maps.json'))).each { |k, m| m['boss'].each { |b| bosses << [k.to_i] + b[0, 4] } if maps[k.to_i] }
points = Hash.new { |h, k| h[k] = [] }
fires.each_with_index  { |f, i| points[f[0]] << [[:f, i], f[1], f[2]] }
bosses.each_with_index { |b, i| points[b[0]] << [[:b, i], b[1], b[2]] }

arrivals = (exits.map { |e| e[2].map(&:last) }.flatten(1).compact.select { |to| maps[to[0]] } + fires.map { |f| f[0, 3] }).uniq

#--- Walking
$open = []
def open_gates(list)
  $open = list
  GATES.each_with_index { |g, i| $game_switches[g[2]] = list.include?(i) if g[0] == :reg }
end

def passable?(id, x, y, d)
  return true if $open.any? { |i| GATES[i] == [:tile, id, x, y] }
  $game_map.passable?(x, y, d) || (BOAT_MAPS.include?(id) && $game_map.boat_passable?(x, y))
end

# Steps to every tile you can get to. Exits are touched, not walked through.
def walk(id, start, hot, jumps)
  steps = { start => 0 }
  todo  = [start]
  until todo.empty?
    x, y = here = todo.shift
    n = steps[here] + 1
    next if hot[here] && n > 1 && $open.none? { |i| GATES[i] == [:tile, id, x, y] }
    (jumps[[id, x, y]] || []).each { |to| (steps[to] = n; todo << to) unless steps[to] }
    [2, 4, 6, 8].each do |d|
      to = [$game_map.round_x_with_direction(x, d), $game_map.round_y_with_direction(y, d)]
      next if steps[to] || !$game_map.valid?(*to)
      next unless hot[to] || jumps[[id, *to]] || (passable?(id, x, y, d) && passable?(id, to[0], to[1], 10 - d))
      steps[to] = n
      todo << to
    end
  end
  steps
end

chest_ways = Hash.new { |h, k| h[k] = {} }   # [map, event] => { spot => gates, or nil }
NEXT_TO = [[0, 0], [0, 1], [0, -1], [1, 0], [-1, 0], [0, 2]]
reach = {}
split = []
arrivals.group_by(&:first).each do |id, spots|
  $game_map.setup(id)
  hot = {}
  on_map[id].each { |i| exits[i][1].each { |t| hot[t] = true } }
  regions = (0...$game_map.width).map { |x| (0...$game_map.height).map { |y| $game_map.region_id(x, y) } }.flatten.uniq
  gates = (0...GATES.size).select { |i| g = GATES[i]; g[0] == :reg ? regions.include?(g[1]) : g[1] == id }
  tries = [[]] + gates.map { |i| [i] } + (gates.size > 1 ? [gates] : [])   # closed first, so a gate is only listed if it's needed
  spots.each do |spot|
    ways, near = {}, {}
    tries.each do |open|
      open_gates(open)
      steps = walk(id, spot[1, 2], hot, jumps)
      on_map[id].each { |i| d = exits[i][1].map { |t| steps[t] }.compact.min; ways[i] ||= [i, d] + open if d }
      ChestFinder.all_on(id).each do |e|
        ev = maps[id].events[e]
        near_it = [[0, 0], [0, 1], [0, -1], [1, 0], [-1, 0]].any? { |a, b| steps[[ev.x + a, ev.y + b]] }
        chest_ways[[id, e]][spot] ||= open if near_it
      end
      points[id].each { |k, x, y| d = NEXT_TO.map { |a, b| steps[[x + a, y + b]] }.compact.min; near[k] ||= [k, d] + open if d }
    end
    reach[spot] = [ways.values, near.values]
  end
  ChestFinder.all_on(id).each { |e| spots.each { |s| chest_ways[[id, e]][s] ||= nil } }
  open_gates([])
  found = spots.map { |s| reach[s][0].map(&:first).sort }.uniq
  split << id if found.size > 1 || found[0].size < on_map[id].size
end

File.write(File.join(GEN, 'route.json'), JSON.dump(exits: exits, fires: fires, boss: bosses, reach: reach.to_a, split: split, gates: GATE_PAGES))

no_way, gated = Hash.new { |h, k| h[k] = [] }, {}
chest_ways.each do |(id, e), ways|
  can = ways.values.compact
  gated[[id, e]] = can[0] if !can.empty? && can.none?(&:empty?)
  ways.each { |spot, open| no_way[spot] << e if open.nil? }
end
Tables.put('ChestFinder', 'NO_WAY', "  NO_WAY = {\n" + no_way.map { |s, l| "    #{s.inspect} => #{l.inspect},\n" }.join + "  }\n")
puts "Chests behind a gate (ChestFinder doesn't know about those): #{gated.keys.inspect}" unless gated.empty?
puts "Chests you can't walk to at all: #{chest_ways.select { |_, w| w.values.compact.empty? }.map(&:first).inspect}"

#--- Can everything be reached from the first bonfire, with every door open?
seen = { fires.find { |f| f[0] == 10 }[0, 3] => true }
todo = seen.keys
while (spot = todo.shift)
  (reach[spot] || [[]])[0].each { |i, *_| exits[i][2].map(&:last).compact.each { |to| (seen[to] = true; todo << to) if maps[to[0]] && !seen[to] } }
end
found = seen.keys.map { |s| (reach[s] || [[], []])[1].map(&:first) }.flatten(1).uniq
puts "#{exits.size} exits, #{fires.size} bonfires"
puts "Maps you can't get to: #{(maps.keys - seen.keys.map(&:first)).map { |m| "#{m} #{maps[m].display_name}" }.inspect}  (86 is a variant of 85)"
puts "Bonfires you can't get to: #{((0...fires.size).to_a - found.select { |k, _| k == :f }.map(&:last)).map { |i| fires[i][3] }.inspect}"
