# Exit Labels: every exit in the game, checked by walking into it with the
# game's own event.
require_relative '../config'
ARGV.replace([Cfg.mod('ExitLabels')]) if ARGV.empty?
require_relative 'harness'
L = ExitLabels
srand 3
bad = []; n = 0; silent = []; wrong = []
names = Hash[Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].map { |f| [f[/\d+(?=\.)/].to_i, load_data(f).display_name] }]
check "the names are the game's own", L::NAMES.all? { |m, t| names[m] == t }
(names.keys - [29, 112, 120]).sort.each do |m|
  4.times do |round|
    (1..600).each { |i| $game_switches[i] = round > 0 && rand < 0.4 } unless round == 0 && m == 1
    $game_variables[34] = round
    $game_map.setup(m)
    $game_map.events.each do |id, ev|
      next unless ev.trigger == 1 && ev.list && ev.list.any? { |c| c.code == 201 }
      to = L.destination(ev.list)
      if to.nil?
        silent << [m, id]
        next
      end
      n += 1
      $game_player.instance_variable_set(:@transferring, false)
      play_event(ev.list, id) { $game_player.transfer? }
      real = $game_player.transfer? ? $game_player.instance_variable_get(:@new_map_id) : nil
      wrong << [m, id, to, real] unless real == to
      $game_player.instance_variable_set(:@transferring, false)
    end
  end
end
check "#{n} exits lead where the label says#{wrong.empty? ? '' : ": #{wrong.uniq.first(5).inspect}"}", wrong.empty? && n > 1500
puts "        without a label (questions, fights, same map): #{silent.uniq.map { |a, b| "M#{a}E#{b}" }.join(' ')}"
(1..600).each { |i| $game_switches[i] = false }
check "a place without a name gets no label", L.text(70, 110).nil?
check "same zone or not", L.text(10, 11) == "Another part of Holy Forest" && L.text(14, 10) == "To Holy Forest"

$game_map.setup(1); $game_map.interpreter.clear
gs = L.exits
check "side-by-side tiles share one label", gs.size < $game_map.events.values.count { |e| e.trigger == 1 } && gs.all? { |g| g[1].size > 0 }
g = gs[0]; x, y = g[1][0]
$game_player.moveto(x, y); map_scene
s = ExitLabelSprites.new; 20.times { s.update }
sp = s.instance_variable_get(:@sprites)
check "shows up close (#{g[0]})", sp[g] && sp[g].opacity == 255
check "stays inside the screen", sp.values.all? { |q| q.x >= 0 && q.y >= 0 && q.x + q.bitmap.width <= 640 && q.y + 26 <= 480 }
$game_message.add("x"); s.update
check "hides while someone talks", sp.empty?
$game_message.clear; s.update; far = ExitLabels::RANGE
$game_player.moveto(*(0...$game_map.width).to_a.product((0...$game_map.height).to_a).find { |a, b| gs.all? { |q| q[1].all? { |c, d| (a - c).abs > far || (b - d).abs > far } } })
20.times { s.update }
check "fades out when you walk away", sp.empty?
over = 0
(names.keys - [29, 112, 120]).each do |m|
  $game_map.setup(m)
  L.exits.each do |t, tiles|
    $game_player.moveto(*tiles[0]); s = ExitLabelSprites.new; 2.times { s.update }
    b = s.instance_variable_get(:@sprites).values.map { |q| [q.x, q.y, q.bitmap.width] }
    b.combination(2) { |p, q| over += 1 if (p[1] - q[1]).abs < 26 && p[0] < q[0] + q[2] && q[0] < p[0] + p[2] }
    over += 1 if b.any? { |a, c, w| a < 0 || c < 0 || a + w > 640 || c + 26 > 480 }
  end
end
check "labels never overlap or leave the screen, at any exit", over == 0
finish
