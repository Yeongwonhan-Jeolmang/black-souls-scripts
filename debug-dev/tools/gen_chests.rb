# Finds every chest and glowing pickup in the game's maps, and the zone names.
#
#   ruby tools/gen_chests.rb            compare with ChestFinder.rb and ExitLabels.rb
#   ruby tools/gen_chests.rb --write    put the tables in those scripts
require_relative '../config'
require_relative 'tables'
ARGV.replace([Cfg.mod('GodMode')])   # the harness needs some mod to load
require_relative '../emu/harness'

TEST_MAPS = [29, 112, 120]    # the developers' own, never visited
SKIP      = [[10, 37]]        # a test pickup nobody can reach
NO_SWITCH = [71, 74]          # maps whose pickups don't use self switch A

# What one event page is: [graphic, gives something?, sets a self switch?, fight?]
def pickup(page)
  graphic = page.graphic.character_name
  return nil unless %w[!Flame !Chest].include?(graphic) && page.trigger == 0
  gives = page.list.any? { |c| ([126, 127, 128].include?(c.code) && c.parameters[1] == 0) || (c.code == 125 && c.parameters[0] == 0) }
  fight = page.list.any? { |c| c.code == 301 }
  [graphic, gives || fight, page.list.any? { |c| c.code == 123 && c.parameters[1] == 0 }, fight]
end

def conditions(page)
  c = page.condition
  list = []
  list << [:sw, c.switch1_id]                     if c.switch1_valid
  list << [:sw, c.switch2_id]                     if c.switch2_valid
  list << [:var, c.variable_id, c.variable_value] if c.variable_valid
  list << [:self, c.self_switch_ch]               if c.self_switch_valid
  list << [:item, c.item_id]                      if c.item_valid
  list
end

rows, special, mimics, names = [], [], [], []
Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].sort.each do |file|
  id  = file[/\d+(?=\.)/].to_i
  next if TEST_MAPS.include?(id)
  map = load_data(file)
  names << [id, map.display_name] unless map.display_name.empty?
  flames, chests = [], []
  map.events.sort.each do |i, event|
    next if SKIP.include?([id, i])
    kinds = event.pages.map { |p| pickup(p) }
    next unless kinds.any? { |k| k && k[1] && (k[2] || NO_SWITCH.include?(id)) }
    (kinds.compact.any? { |k| k[0] == '!Chest' } ? chests : flames) << i
    mimics << [id, i] if kinds.compact.any? { |k| k[3] }
    conds  = event.pages.map { |p| conditions(p) }
    states = kinds.each_with_index.map do |k, n|
      if k && k[1] then :left
      elsif conds[n].include?([:self, 'A']) || conds[n] == [[:sw, 34]] then :done
      else :none
      end
    end
    special << [[id, i], conds.zip(states)] unless conds == [[], [[:self, 'A']]] && states == [:left, :done]
  end
  rows << [id, flames, chests] unless flames.empty? && chests.empty?
end

Tables.put('ChestFinder', 'EVENTS', "  EVENTS = {\n" + rows.map { |id, a, b| "    #{(id.to_s + ' ').ljust(4)}=> [#{a.inspect}, #{b.inspect}],\n" }.join + "  }\n")
Tables.put('ChestFinder', 'MIMICS', "  MIMICS = #{mimics.inspect}\n")
Tables.put('ChestFinder', 'SPECIAL', "  SPECIAL = {\n" + special.map { |k, v| "    #{k.inspect} => #{v.inspect},\n" }.join + "  }\n")

# ("Kill" is the unnamed room behind the library.)
# Zone names only need a look when the game adds maps, so they're listed, not written.
known = File.read(Cfg.mod('ExitLabels'), encoding: 'UTF-8')[/  PLACES = \{.*?\n  \}/m]
zones = names.group_by { |_, n| n }.map { |n, l| [n, l.map(&:first)] }
missing = zones.reject { |n, maps| n == "Kill" || known.include?("\"#{n}\" => ") && maps.all? { |m| known =~ /[\[ ]#{m}[,\]]/ } }
puts "Zone names: #{zones.size} in the game, #{missing.empty? ? 'all in ExitLabels' : "not in ExitLabels: #{missing.inspect}"}"
puts "#{rows.map { |r| r[1].size + r[2].size }.inject(:+)} chests and pickups on #{rows.size} maps"
