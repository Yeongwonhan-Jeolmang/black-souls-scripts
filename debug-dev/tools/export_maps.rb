# Writes the maps as JSON for the Python tools: tiles, exits, bonfires,
# bosses, chests, and everyone standing around. Uses the tables in
# BossTracker.rb and ChestFinder.rb.
#
#   ruby tools/export_maps.rb     -> work\gen\maps.json, tilesets.json, people.json
require_relative '../config'
ARGV.replace(%w[BossTracker ChestFinder].map { |m| Cfg.mod(m) })
require_relative '../emu/harness'
require 'fileutils'
GEN = File.join(Cfg::ROOT, 'work', 'gen')
FileUtils.mkdir_p(GEN)

def reward(command)
  [$data_items, $data_weapons, $data_armors][command.code - 126][command.parameters[0]].name
end

def weak_to(enemy)
  (1..12).select { |e| enemy.element_rate(e) > 1 }.map { |e| BossTracker::ELEMENTS[e] }.join(', ')
end

# Which bosses in the Boss Tracker is this battle? Their switches must be set
# after winning it, and one of their enemies must be in it.
def bosses_in(list, at, map_id, event_id)
  command = list[at]
  after = list[at + 1..-1].take_while { |c| !(c.code == 603 && c.indent == command.indent) }
  records = after.map { |c|
    if c.code == 121 && c.parameters[2] == 0 then (c.parameters[0]..c.parameters[1]).map { |s| [:sw, s] }
    elsif c.code == 123 && c.parameters[1] == 0 then [[:ss, map_id, event_id, c.parameters[0]]]
    else [] end
  }.flatten(1)
  members = $data_troops[command.parameters[1]].members.map(&:enemy_id)
  found = []
  BossTracker::BOSSES.each do |page, bosses|
    bosses.each do |b|
      wanted = b.records.map { |r| r[0] == :all ? r[1..-1].map { |s| [:sw, s] } : [r] }.flatten(1)
      ids = case b.name
            when 'Behemoth' then [122, 127]
            when /Hansel/   then [117, 299, 300]
            else BossTracker.enemies(b).map { |e| e.is_a?(Array) ? e[0] : e }
            end
      found << [b.name, page.to_s, BossTracker.hp_text(b), BossTracker.weak_text(b), b.where] if (records & wanted).any? && (members & ids).any?
    end
  end
  found
end

maps, people = {}, {}
$game_switches[16] = $game_switches[25] = $game_switches[70] = true   # so the people of the normal story show
Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].sort.each do |file|
  id  = file[/\d+(?=\.)/].to_i
  map = load_data(file)
  t   = map.data
  h = { id: id, name: map.display_name, w: map.width, h: map.height, ts: map.tileset_id,
        par: map.parallax_show ? map.parallax_name : '',
        tiles: [(0...4).map { |z| (0...map.height).map { |y| (0...map.width).map { |x| t[x, y, z] } } }.flatten.pack('v*')].pack('m0'),
        exits: [], items: [], fires: [], boss: [], evt: [], pickups: [] }
  map.events.each do |i, event|
    here = [event.x, event.y]
    event.pages.each_with_index do |page, n|
      list = page.list
      h[:evt] << here + [page.graphic.tile_id, page.priority_type] if n == 0 && page.graphic.tile_id > 0 && !page.condition.switch1_valid && !page.condition.variable_valid
      moves = list.select { |c| c.code == 201 && c.parameters[0] == 0 }
      if [0, 1].include?(page.trigger) && moves.map { |c| c.parameters[1] }.uniq.size == 1 && list.none? { |c| c.code == 301 } && [id, i] != [10, 25]
        h[:exits] << here + moves[0].parameters[1, 3]
      end
      h[:fires] << here if list.any? { |c| c.code == 401 && c.parameters[0].include?('BONFIRE LIT') }
      if ChestFinder.all_on(id).include?(i)
        names = list.select { |c| [126, 127, 128].include?(c.code) && c.parameters[1] == 0 }.map { |c| c.parameters[3] > 1 ? "#{reward(c)} ×#{c.parameters[3]}" : reward(c) }
        souls = list.find { |c| c.code == 125 && c.parameters[0] == 0 }
        names << "#{list.find { |c| c.code == 125 }.parameters[2]} souls" if souls
        kind = ChestFinder.mimic?(id, i) ? 'm' : ChestFinder.chest?(id, i) ? 'c' : 'p'
        h[:items] << here + [kind, names.uniq.join(', ')] unless names.empty? && kind != 'm'
      end
      list.each_with_index do |c, at|
        bosses_in(list, at, id, i).each { |b| h[:boss] << here + b } if c.code == 301 && c.parameters[0] == 0
      end
    end
  end
  ChestFinder.all_on(id).each do |i|
    e = map.events[i]
    h[:pickups] << [e.x, e.y, i, ChestFinder.mimic?(id, i) ? 'm' : ChestFinder.chest?(id, i) ? 'c' : 'p']
  end
  [:exits, :items, :fires, :boss, :evt].each { |k| h[k].uniq! }
  maps[id] = h

  # Everyone you'd see standing there.
  $game_map.setup(id)
  people[id] = $game_map.events.map { |i, e|
    page = e.instance_variable_get(:@page)
    next if page.nil? || page.graphic.character_name.empty?
    pages  = map.events[i].pages
    fight  = (page.list + pages.map(&:list).flatten(1)).find { |c| c.code == 301 && c.parameters[0] == 0 }
    troop  = fight && $data_troops[fight.parameters[1]]
    foes   = troop ? troop.members.map(&:enemy_id).group_by { |z| z }.map { |z, a| [z, a.size] } : []
    if foes.empty? && page.list.any? { |c| c.code == 301 && c.parameters[0] == 2 }   # fights from the map's own list
      region = $game_map.region_id(e.x, e.y)
      fights = map.encounter_list.select { |z| z.region_set.empty? || z.region_set.include?(region) }
      fights = map.encounter_list if fights.empty?
      foes   = fights.map { |z| $data_troops[z.troop_id].members.map(&:enemy_id) }.flatten.uniq.map { |z| [z, 0] }
    end
    foes = foes.map { |z, count| en = Game_Enemy.new(0, z); [en.original_name, count, en.mhp, weak_to(en)] }
    g = page.graphic
    asks = pages.any? { |p| codes = p.list.map(&:code); codes.include?(301) && codes.include?(102) }
    { x: e.x, y: e.y, file: g.character_name, index: g.character_index, dir: g.direction, step: g.pattern,
      talks: page.list.any? { |c| [101, 401].include?(c.code) }, trigger: page.trigger, asks: asks, foes: foes }
  }.compact
end

sets = $data_tilesets.compact.map { |t| [t.id, { names: t.tileset_names, flags: (0...8192).map { |i| t.flags[i] } }] }.to_h
story = ChestFinder::SPECIAL.keys - ChestFinder::MIMICS
File.write(File.join(GEN, 'maps.json'), JSON.dump(maps))
File.write(File.join(GEN, 'tilesets.json'), JSON.dump(sets))
File.write(File.join(GEN, 'people.json'), JSON.dump(people))
File.write(File.join(GEN, 'story.json'), JSON.dump(story.sort))
puts "#{maps.size} maps, #{maps.values.map { |m| m[:exits].size }.inject(:+)} exit tiles, #{maps.values.map { |m| m[:pickups].size }.inject(:+)} chests and pickups"
