# Mod Menu with only God Mode installed: the others still show, marked as not
# installed, and can't be switched on.
require_relative '../config'
ARGV.replace(%w[GodMode ModMenu].map { |m| Cfg.mod(m) })
require_relative 'harness'
ents = ModMenu.entries
check "all 19 entries listed", ents.size == 19
check "the missing ones say so", ents.reject(&:available?).map(&:missing).sort == %w[AlwaysEscape.rb BonfireTeleport.rb BossTracker.rb ChestFinder.rb EndingTracker.rb ExitLabels.rb FairyTaleTracker.rb FreeUpgrades.rb InfiniteFlasks.rb ItemGiver.rb KeepSouls.rb NoHScenes.rb NoSin.rb OneHitKill.rb QuestTracker.rb SoulEditor.rb StealthMode.rb]
sc = Scene_ModMenu.new; SceneManager.instance_variable_set(:@scene, sc); sc.start
list = sc.instance_variable_get(:@list)
["Keep Souls", "Item Giver"].each do |l|
  list.select(ents.index { |e| e.label == l }); sc.on_entry; sc.on_options
  check "#{l}: selecting it does nothing", SceneManager.scene.equal?(sc) && !File.exist?('ModToggles.dat') && !sc.instance_variable_get(:@options).active
end
list.select(0); b = GodMode.enabled?; sc.on_entry
check "God Mode still switches", GodMode.enabled? != b
finish
