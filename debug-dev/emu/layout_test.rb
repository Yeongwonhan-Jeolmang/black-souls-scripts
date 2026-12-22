# Does all the text in the mods' screens fit? Widths are measured from the
# game's own font. The engine squeezes text that is too wide; up to 5% isn't
# noticeable, anything more is reported (20% for the longest item names).
require_relative 'harness'
SWITCHES = (127..145).to_a + [382, 383, 384, 391]
SWITCHES.each { |i| $game_switches[i] = true }
$game_party.gain_gold(99_999_999)
def tight(label)
  w = $WINDOWS.reject(&:disposed?).select { |x| x.contents }
  bad = w.map { |x| x.contents.ops.select { |o| o[0] == 'text' && o[5].strip.size > 0 && o[11] > o[3] * 1.05 }.map { |o| "#{o[5]} (#{o[11]} in #{o[3]})" } }.flatten.uniq
  off = w.select { |x| x.visible && (x.x < 0 || x.y < 0 || x.x + x.width > 640 || x.y + x.height > 480) }
  check "#{label}: text fits#{bad.empty? ? '' : ': ' + bad.first(6).join(' | ')}", bad.empty?
  check "#{label}: windows are on screen", off.empty?
end
def open_scene(klass)
  $WINDOWS.clear; map_scene; SceneManager.call(klass); s = SceneManager.scene
  s.prepare(BonfireTeleport.destinations) if s.respond_to?(:prepare) && klass != Scene_ModMenu
  s.start; s
end
s = open_scene(Scene_ModMenu); tight("Mod Menu")
l = s.instance_variable_get(:@list)
ModMenu.entries.each_with_index { |e, i| l.select(i); tight("Mod Menu help, #{e.label}") }
ModMenu.entries.each_with_index { |e, i| next if e.options.empty?; l.select(i); s.on_options; o = s.instance_variable_get(:@options); e.options.each_index { |k| o.select(k); tight("options of #{e.label}") }; s.on_options_close }
s = open_scene(Scene_BonfireTeleport); tight("Bonfire Teleport")
s = open_scene(Scene_QuestTracker); tight("Quest Tracker")
[QuestTracker::WARNINGS.map { |w| [w.title, "Later", :plain, w.text] }, QuestTracker.rows(:princesses), QuestTracker.rows(:companions)].each_with_index do |rows, i|
  w = s.instance_variable_get(:@list_window)
  w.instance_variable_set(:@rows, rows); w.create_contents; w.refresh
  rows.each_index { |k| w.select(k); w.update_help; tight("Quest Tracker, #{QuestTracker::TABS[i][0]} line #{k + 1}") }
end
FairyTaleTracker.toggle_where
s = open_scene(Scene_FairyTaleTracker)
w = s.instance_variable_get(:@list_window)
FairyTaleTracker::TALES.each_index { |k| w.select(k); w.update_help; tight("Fairy Tale Tracker line #{k + 1}") }
FairyTaleTracker.toggle_where; w.update_help; tight("Fairy Tale Tracker, places hidden")
s = open_scene(Scene_SoulEditor); tight("Soul Editor")
c = s.instance_variable_get(:@command)
3.times { |i| c.select(i); s.on_command; s.instance_variable_get(:@amount).set_number(99_999_999); tight("Soul Editor amount"); s.on_amount_cancel }
ModSettings.set_opt(ItemGiver, :ALLOW_STORY_ITEMS, true)
s = open_scene(Scene_ItemGiver); tight("Item Giver")
ItemGiver.categories.each { |label, sym|
  w = s.instance_variable_get(:@list_window); w.category = sym
  seen = []
  ItemGiver.list(sym).each_index { |i| next unless i % 10 == 0; w.top_row = i; seen += w.contents.ops.select { |o| o[0] == 'text' && o[11] > o[3] * 1.2 }.map { |o| o[5] } }
  check "Item Giver, #{label}: names fit#{seen.empty? ? '' : ': ' + seen.uniq.first(5).join(' | ')}", seen.empty? }
finish
