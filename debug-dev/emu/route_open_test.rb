# Route Finder with every door open: from every bonfire to every zone, bonfire
# and boss, through exits you can really walk to.
require_relative '../config'
ARGV.replace([Cfg.mod('RouteFinder')]) if ARGV.empty?
require_relative 'harness'
require_relative 'route_walk'

open_everything
bad = []; far = 0
targets = R::ZONES.map { |z, _| [:zone, z] } + (0...R::BONFIRES.size).map { |i| [:f, i] } + R.bosses.map { |_, i| [:b, i] }
follow_all(STARTS, targets).each do |s, t, r|
  next if r == :none && ONE_WAY.include?(NAMES[s[0]])
  r.is_a?(Integer) ? far = [far, r].max : bad << [NAMES[s[0]], R.target_name(t), r]
end
puts "        not reachable even then: #{bad.map { |b| b[1, 2] }.uniq.inspect}" unless bad.empty?
check "everything opened: all routes from #{STARTS.size} bonfires arrive (longest #{far} exits)", (bad.map { |b| b[1] }.uniq - ["A dark place", "Singing Bone"]).empty?
finish
