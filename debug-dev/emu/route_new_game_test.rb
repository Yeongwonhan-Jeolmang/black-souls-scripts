# Route Finder at the start of the game: follow the routes from every bonfire
# to every zone, through exits you can really walk to.
require_relative '../config'
ARGV.replace([Cfg.mod('RouteFinder')]) if ARGV.empty?
require_relative 'harness'
require_relative 'route_walk'

closed = 0; bad = []; n = 0
follow_all(STARTS, R::ZONES.map { |z, _| [:zone, z] }).each do |s, t, r|
  n += 1
  r == :closed ? closed += 1 : (bad << [NAMES[s[0]], t[1], r] unless r.is_a?(Integer) || (r == :none && ONE_WAY.include?(NAMES[s[0]])))
end
check "new game: #{n - closed} routes walked to the end, #{closed} are closed#{bad.empty? ? '' : ": #{bad.first(5).inspect}"}", bad.empty? && closed > 40
finish
