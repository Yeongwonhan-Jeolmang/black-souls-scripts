# Fairy Tale Tracker: names, shelves and places against the game's data.
require_relative '../config'
ARGV.replace([Cfg.mod('FairyTaleTracker')]) if ARGV.empty?
require_relative 'harness'
F = FairyTaleTracker
check "all 32, each once", F::TALES.map(&:item).sort == (273..304).to_a
norm = lambda { |s| s.downcase.gsub(/[^a-z]/, '') }
bad = F::TALES.reject { |t| norm[$data_items[t.item].name].include?(norm[t.name]) }
check "names match the game's items#{bad.empty? ? '' : ": #{bad.map(&:name).join(', ')}"}", bad.empty?
bad = F::TALES.reject do |t|
  pages = load_data(sprintf('Data/Map%03d.rvdata2', t.shelf[0])).events[t.shelf[1]].pages
  l = pages[0].list
  l.any? { |c| c.code == 126 && c.parameters[0] == t.item && c.parameters[1] == 1 } && l.any? { |c| c.code == 123 && c.parameters[0] == 'A' }
end
check "every shelf is the right one#{bad.empty? ? '' : ": #{bad.map(&:name).join(', ')}"}", bad.empty?
check "nothing found at first", F.found == 0
$game_party.gain_item($data_items[279], 1)
t = F::TALES.find { |x| x.item == 279 }
check "in the bag", F.state(t) == :bag && F.found == 1
$game_map.setup(101); $game_map.interpreter.setup($game_map.events[15].list, 15); run_event
check "put on its shelf by the game's own event: still counts", F.state(t) == :shelf && F.found == 1 && F.placed == 1
a = F.show_where?; F.toggle_where; b = F.show_where?; F.toggle_where
check "places are hidden at first, and Enter's toggle works both ways", !a && b && !F.show_where?
finish
