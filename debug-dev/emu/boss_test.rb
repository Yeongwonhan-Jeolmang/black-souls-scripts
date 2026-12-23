# Boss Tracker: every boss, its record and its enemies against the fights in
# the game's maps.
require_relative '../config'
ARGV.replace([Cfg.mod('BossTracker')]) if ARGV.empty?
require_relative 'harness'
B = BossTracker
ALL = B::BOSSES.values.flatten
# [map, troop, records set by winning]
FIGHTS = []
Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].sort.each do |f|
  id = f[/\d+(?=\.)/].to_i
  next if [29, 112, 120].include?(id)
  load_data(f).events.each { |i, ev| ev.pages.each { |pg| pg.list.each_with_index { |c, j|
    next unless c.code == 301 && c.parameters[0] == 0
    win = pg.list[j + 1..-1].take_while { |x| !(x.code == 603 && x.indent == c.indent) }
    rec = win.map { |x| x.code == 121 && x.parameters[2] == 0 ? (x.parameters[0]..x.parameters[1]).map { |s| [:sw, s] } : x.code == 123 && x.parameters[1] == 0 ? [[:ss, id, i, x.parameters[0]]] : [] }.flatten(1)
    FIGHTS << [id, c.parameters[1], rec] } } }
end
NAMES = Hash[Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].map { |f| [f[/\d+(?=\.)/].to_i, load_data(f).display_name] }]
flat = lambda { |b| b.records.map { |r| r[0] == :all ? r[1..-1].map { |s| [:sw, s] } : [r] }.flatten(1) }
ids = lambda { |l| l.map { |e| e.is_a?(Array) ? e[0] : e } }
bad = ALL.map { |b|
  mine = FIGHTS.select { |_, t, rec| (rec & flat[b]).any? && ($data_troops[t].members.map(&:enemy_id) & ids[B.enemies(b)]).any? }
  miss = ids[B.enemies(b)] - mine.map { |_, t, _| $data_troops[t].members.map(&:enemy_id) }.flatten
  turns = mine.map { |_, t, _| $data_troops[t].pages.map { |p| p.list.select { |c| c.code == 336 }.map { |c| c.parameters[1] } } }.flatten
  heal  = mine.map { |_, t, _| $data_troops[t].pages.select { |p| p.list.any? { |c| c.code == 334 } }.map { |p| p.list.select { |c| c.code == 336 }.map { |c| c.parameters[1] } } }.flatten
  puts "        #{b.name.ljust(26)} #{b.where.ljust(56)} #{mine.map { |m, _, _| NAMES[m] }.uniq.join(', ')}" if ARGV.include?('-v') || ENV['SHOW']
  err = []
  err << "no fight" if mine.empty?
  err << "missing #{miss}" unless miss.empty?
  err << "refills #{b.refills - heal}" unless (b.refills - heal).empty?
  err << "forms" unless (b.forms - turns).empty? && ((heal - b.refills) - [241]).empty?
  err.empty? ? nil : "#{b.name}: #{err.join(', ')}"
}.compact
check "#{ALL.size} bosses match their fights#{bad.empty? ? '' : ": #{bad.join(' | ')}"}", bad.empty?
check "names are unique on each page", B::BOSSES.values.all? { |l| l.map(&:name).uniq.size == l.size }
# Every fight that gives a Steam achievement should be on the list.
got = {}
Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].each do |f|
  id = f[/\d+(?=\.)/].to_i; next if [29, 112, 120].include?(id)
  load_data(f).events.each { |_, ev| ev.pages.each { |pg| t = nil
    pg.list.each { |c| t = c.parameters[1] if c.code == 301 && c.parameters[0] == 0
      t = nil if c.code == 603
      got[c.parameters[0][/set_achievement '(\w+)'/, 1]] ||= t if t && [355, 655].include?(c.code) && c.parameters[0] =~ /set_achievement/ } } }
end
known = ALL.map { |b| ids[B.enemies(b)] + b.refills + b.forms }.flatten + [127, 116, 299, 300]
left = got.reject { |_, t| ($data_troops[t].members.map(&:enemy_id) & known).any? }
check "every boss with an achievement is listed (#{got.size})#{left.empty? ? '' : ": #{left.inspect}"}", left.empty?

check "nothing beaten in a new game", ALL.none? { |b| B.beaten?(b) } && B.count[0] == 0
frog = ALL.find { |b| b.name == "Princess Frog" }
check "weakness by part", B.weak_text(frog) == "Ice"
mer = ALL.find { |b| b.name == "Princess Little Mermaid" }
check "weakness of a later form", B.weak_text(mer) == "Lightning (later form)" && B.resist_text(mer) == "Fire (later form). Immune to Water (later form)"
cin = ALL.find { |b| b.name == "Princess Cinderella" }
check "HP of both forms", B.hp_text(cin) == "23,000, then a new form with 80,000"
sue = ALL.find { |b| b.name == "Mary Sue" }
check "HP of three forms", B.hp_text(sue) == "20,000, then forms with 80,000 and 100,000"
$game_variables[60] = 2
check "HP follows the difficulty", B.hp_text(cin) == "39,100, then a new form with 136,000"
$game_variables[60] = 0
b = ALL.find { |x| x.name == "Behemoth" }
a = B.hp_text(b); $game_switches[35] = true
check "Behemoth is stronger the second time", a == "20,000" && B.hp_text(b) == "40,000"
hg = ALL.find { |x| x.name == "Hansel & Gretel" }
a = B.hp_text(hg); $game_switches[547] = true; k = B.hp_text(hg); $game_switches[547] = false; $game_switches[548] = true
check "Hansel and Gretel follow their story", a == "Hansel 3,500, Gretel 3,500" && k == "5,000" && B.state(hg) == :gone
$game_switches[434] = true
check "a covenant shows as one", B.state(frog) == :covenant
$game_switches[179] = true
check "beaten counts first", B.state(frog) == :beaten && B.count[0] == 1
bap = ALL.find { |x| x.name == "Black Judge Baphomet" }
$game_switches[557] = true; k = B.beaten?(bap); $game_switches[530] = true
check "ending D doesn't count as beating Baphomet", k && !B.beaten?(bap)
finish
