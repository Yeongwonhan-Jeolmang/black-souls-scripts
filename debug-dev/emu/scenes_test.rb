# No H-Scenes: every choice in the game, every scene call, and the events
# that have to keep working.
require_relative '../config'
ARGV.replace([Cfg.mod('NoHScenes')]) if ARGV.empty?
require_relative 'harness'
class << NoHScenes; attr_accessor :on, :rape, :others; def opt(n); n == :ENABLED ? @on : n == :RAPE_CHOICE ? (@rape || :hide) : n == :HIDE_CHOICES ? @others != false : true; end; end
H = NoHScenes
raw = lambda { |i| $game_switches.instance_variable_get(:@data)[i] }
H.on = false
check "off: the game's own setting decides", !$game_switches[20] && ($game_switches[20] = true; $game_switches[20])
$game_switches[20] = false
H.on = true
check "on: reads as skipped, but the save isn't changed", $game_switches[20] && !raw[20]

lists = Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].map { |f| m = f[/\d+(?=\.)/].to_i
  m == 29 ? [] : load_data(f).events.map { |i, e| e.pages.map { |pg| [m, i, pg.list] } }.flatten(1) }.flatten(1)
lists += $data_common_events.compact.map { |c| [10, 0, c.list] }
choices = []
lists.each { |m, i, l| l.each_with_index { |c, j| choices << [m, i, l, j] if c.code == 102 } }
bad = []; hidden = 0
choices.each do |m, i, l, j|
  $game_map.instance_variable_set(:@map_id, m)
  list, cancel = l[j].parameters
  kept = H.choices(list) or next
  hidden += list.size - kept.size
  bad << [m, i, "nothing left"] if kept.empty?
  $game_message.clear
  it = Game_Interpreter.new; it.instance_variable_set(:@indent, 0)
  it.setup_choices([list, cancel])
  kept.each_with_index { |(o, _), n| $game_message.choice_proc.call(n); bad << [m, i, "wrong branch"] if it.instance_variable_get(:@branch)[0] != o }
  type = $game_message.choice_cancel_type
  if type > 0
    $game_message.choice_proc.call(type - 1)
    bad << [m, i, "Esc"] if it.instance_variable_get(:@branch)[0] != cancel - 1
  end
end
$game_message.clear
check "#{choices.size} choices: #{hidden} options removed, the rest lead where they did#{bad.empty? ? '' : ": #{bad.first(5).inspect}"}", bad.empty? && hidden > 90

# The "Rape" choice: hidden or greyed out, in the game's own choice window.
require_relative 'real_keys'
mine = choices.select { |_, _, l, j| l[j].parameters[0].include?("Rape") }
class Cw < Window_ChoiceList; def initialize; super(Struct.new(:y, :height).new(360, 120)); end; end
shown = lambda do |c|
  m, i, l, j = c; $game_map.instance_variable_set(:@map_id, m); $game_message.clear
  it = Game_Interpreter.new; it.instance_variable_set(:@indent, 0); it.setup_choices(Marshal.load(Marshal.dump(l[j].parameters)))
  w = Cw.new; w.start; w.openness = 255; [w, it]
end
[true, false].each do |others|
  H.others = others; H.rape = :hide
  check "'Rape' hidden in all #{mine.size} places#{' (other choices kept)' unless others}", mine.size > 60 && mine.all? { |c| shown.call(c); $game_message.choices.size > 0 && !$game_message.choices.include?("Rape") }
  H.rape = :grey
  wrong = mine.reject do |c|
    w, it = shown.call(c); at = $game_message.choices.index("Rape"); next false unless at
    w.select_symbol(:choice); w.instance_variable_set(:@index, at)
    $HELD = []; Input.update; $HELD = [:C]; Input.update; w.update; $HELD = []; Input.update
    stuck = w.active && it.instance_variable_get(:@branch)[0].nil?
    rest = (0...w.item_max).reject { |n| n == at }.all? { |n| w.command_enabled?(n) }
    # Another one still works, and leads where it did.
    n = (0...w.item_max).find { |x| x != at }; w.instance_variable_set(:@index, n); w.activate
    $HELD = [:C]; Input.update; w.update; $HELD = []; Input.update
    to = it.instance_variable_get(:@branch)[0]
    text = c[2][c[3]].parameters[0][to] if to
    stuck && rest && !w.command_enabled?(at) && [text, H::REWORDED[text]].include?($game_message.choices[n]) && text != "Rape"
  end
  H.rape = :off
  same = mine.all? do |c|
    w, it = shown.call(c); at = $game_message.choices.index("Rape"); next false unless at && w.command_enabled?(at)
    w.instance_variable_set(:@index, at); $HELD = []; Input.update; $HELD = [:C]; Input.update; w.update; $HELD = []; Input.update
    to = it.instance_variable_get(:@branch)[0]
    to && c[2][c[3]].parameters[0][to] == "Rape" && NoHScenes.skip?(H::SCENES[0])
  end
  check "  off: there and works as in the game, scenes still skipped", same
  check "  greyed out: there, Enter does nothing on it, the others work#{': ' + wrong.first(3).map { |c| c[0, 2] }.inspect unless wrong.empty?}", wrong.empty?
end
c = choices.find { |_, _, l, j| l[j].parameters[0].include?("Buy her body") }; H.others = true; shown.call(c)
check "  the other scene choices are still gone", !$game_message.choices.include?("Buy her body")
H.others = false; shown.call(c); check "  and stay when 'Remove choices' is off", $game_message.choices.include?("Buy her body")
H.on = false; H.others = true; w, = shown.call(mine[0]); check "  mod off: nothing is greyed out", (0...w.item_max).all? { |n| w.command_enabled?(n) }
H.on = true; H.rape = :hide; $game_message.clear

# No choice that still shows a scene's name, and nothing that starts one.
ran = []
class Game_Interpreter
  alias t_117 nohscenes_command_117
  def nohscenes_command_117; ($ran ||= []) << @params[0]; end
end
srand 4; $ran = []
with = lists.select { |_, _, l| l.any? { |c| c.code == 117 && H::SCENES.include?(c.parameters[0]) } }
$game_party.gain_gold(9_000_000)
class Game_Interpreter
  %w[201 301 351 352 353 354].each { |c| alias_method "t_#{c}", "command_#{c}"; define_method("command_#{c}") { @branch[@indent] = 0 } }
end
with.each do |m, i, l|
  4.times { |a| $game_map.setup(m) if a == 0; play_event(l, i, a, 1500) }
end
check "#{with.size} events with a scene, all kinds of answers: none starts", with.size > 60 && ($ran & H::SCENES).empty?
class Game_Interpreter
  alias nohscenes_command_117 t_117
  %w[201 301 351 352 353 354].each { |c| alias_method "command_#{c}", "t_#{c}" }
end
check "not even when called directly", (H::SCENES + H::BATHS).all? { |n| H.skip?(n) } && !H.skip?(1)

# Red Hood: paying her still works.
page = load_data('Data/Map005.rvdata2').events[11].pages
$game_map.setup(5); $game_switches[308] = true
gold = $game_party.gold
said = []
class Game_Message; alias t_add add; def add(t); ($said ||= []) << t; t_add(t); end; end
$said = []
play_event(page[0].list, 11, 0)
check "Red Hood: 3,000 souls paid, and she can be asked to join", $game_party.gold == gold - 3000 && $game_switches[405]
check "...with nothing said in between", $said.size <= 3
play_event(page[1].list, 11, 0)
check "...and she joins for 100,000", $game_switches[408] && $game_party.gold == gold - 103_000

# Miranda: Esc used to pick the cruel answer.
c = load_data('Data/Map082.rvdata2').events[42].pages.map(&:list).flatten.find { |x| x.code == 102 && x.parameters[0].include?("Become my sex slave") }
Game_Interpreter.new.setup_choices(c.parameters)
check "Miranda: only the companion answer is left", $game_message.choices == ["Become my companion"] && $game_message.choice_cancel_type == 0
$game_message.clear

# The hotel: no booking, and a way out if you're inside.
$game_map.setup(84); it = Game_Interpreter.new
it.setup_choices([["Stay", "Kill", "Leave"], 3])
check "Hotel: no booking", $game_message.choices == ["Kill", "Leave"]; $game_message.clear
(410..419).each { |i| $game_switches[i] = false }; $game_switches[420] = true; $game_map.setup(120); $game_player.moveto(21, 11)
$game_player.instance_variable_set(:@transferring, false)
play_event($game_map.events[2].list, 2, 0) { $game_player.transfer? }
check "Hotel room: you can walk out", $game_player.transfer? && $game_player.instance_variable_get(:@new_map_id) == 84
$game_player.instance_variable_set(:@transferring, false)

# Bathing
river = load_data('Data/Map010.rvdata2').events[35].pages[0].list
$game_switches[16] = true; $game_actors[13].change_level(50, false)
$game_map.setup(10); $said = []
play_event(river, 35) { $game_player.transfer? && ($game_player.instance_variable_set(:@transferring, false); false) }
check "Bathing: walking past just goes on", $said.empty? && !raw[510]
H.on = false
check "off again: everything back", !$game_switches[20] && !$game_switches[510] && H.choices(["Stay", "Rape"]).nil?
finish
