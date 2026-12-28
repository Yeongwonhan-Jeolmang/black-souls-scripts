# Where things are. Every path can be overridden with an environment variable.
#
#   BS_GAME  the game folder (the one with Game.exe and Data\)
#            default: the "game" folder next to this file
#   BS_MODS  the folder with the mod .rb files
#            default: the repo's "scripts" folder
#   BS_ORIG  the game's own Scripts.rvdata2 to load before the mods
#            default: <game>\Data\Scripts.rvdata2 (mods already in it are skipped by name)
module Cfg
  ROOT  = File.expand_path(__dir__)
  GAME  = File.expand_path(ENV['BS_GAME'] || File.join(ROOT, 'game'))
  MODS  = File.expand_path(ENV['BS_MODS'] || File.join(ROOT, '..', 'scripts'))
  DATA  = File.join(GAME, 'Data')
  ORIG  = File.expand_path(ENV['BS_ORIG'] || File.join(DATA, 'Scripts.rvdata2'))
  GFX   = File.join(GAME, 'Graphics')
  WORK  = File.expand_path(ENV['BS_WORK'] || File.join(ROOT, 'work'))   # the tests run in here, so your game folder is never written to
  DATA_COPY = File.join(ROOT, 'work', 'Data')   # one copy of the game's Data that every test reads (run_all gives each parallel worker its own WORK)
  PACK  = File.expand_path(File.join(ROOT, '..', 'Scripts.rvdata2'))

  # The Eclipse is a separate mod with its own Scripts.rvdata2, not in the pack.
  ECLIPSE = File.expand_path(File.join(ROOT, '..', 'the-eclipse'))

  # [slot name in the game's script list, file name], in install order (Mod
  # Menu last). Slots with these names in the game's own Scripts.rvdata2 are
  # skipped, so a copy of the game that already has the mods works too.
  SLOTS = [
    ['God Mode', 'GodMode'], ['One-Hit Kill', 'OneHitKill'], ['Stealth Mode', 'StealthMode'],
    ['Keep Souls', 'KeepSouls'], ['Always Escape', 'AlwaysEscape'], ['No Sin', 'NoSin'],
    ['Infinite Flasks', 'InfiniteFlasks'], ['Free Upgrades', 'FreeUpgrades'],
    ['No Hunters', 'NoHunters'], ['Skeleton Key', 'SkeletonKey'], ['Peaceful Covenants', 'PeacefulCovenants'],
    ['No Deadlines', 'NoDeadlines'], ['Loyal Companions', 'LoyalCompanions'], ['Keep Levelling', 'KeepLevelling'], ['Keep Everything', 'KeepEverything'],
    ['Kill Confirm', 'KillConfirm'],
    ['Sin & Quest Tracker', 'QuestTracker'], ['Fairy Tale Tracker', 'FairyTaleTracker'],
    ['Boss Tracker', 'BossTracker'], ['Ending Tracker', 'EndingTracker'],
    ['Chest Finder', 'ChestFinder'], ['Exit Labels', 'ExitLabels'], ['No H-Scenes', 'NoHScenes'], ['Choice Notes', 'ChoiceNotes'],
    ['Enemy HP Display', 'EnemyHPDisplay'], ['Enemy Weaknesses', 'EnemyWeakness'], ['Turn Order', 'TurnOrder'], ['Damage Preview', 'DamagePreview'], ['Infinite Items', 'InfiniteItems'],
    ['World Map', 'WorldMap'], ['Route Finder', 'RouteFinder'], ['Lost Souls Marker', 'LostSouls'], ['Message Backlog', 'MessageBacklog'],
    ['Pickup Fix', 'PickupFix'], ['Borderless Fullscreen', 'BorderlessFullscreen'], ['Item Giver', 'ItemGiver'], ['Soul Editor', 'SoulEditor'], ['Bonfire Teleport', 'BonfireTeleport'],
    ['Remote Ezwald', 'RemoteEzwald'], ['Shop Anywhere', 'ShopAnywhere'], ['Loadouts', 'Loadouts'],
    ['Mod Menu', 'ModMenu'],
  ]
  SLOT_NAMES = SLOTS.map(&:first)

  def self.mod(name); File.join(MODS, name + '.rb'); end

  # Copy the game's Data folder into work\ the first time (and when it changes).
  def self.prepare_work
    require 'fileutils'
    raise "Game folder not found: #{GAME}\nSet BS_GAME to your BLACK SOULS folder (see README)." unless File.directory?(DATA)
    dst = DATA_COPY
    FileUtils.mkdir_p(dst)
    FileUtils.mkdir_p(WORK)
    Dir[File.join(DATA, '*.rvdata2')].each do |f|
      t = File.join(dst, File.basename(f))
      FileUtils.cp(f, t) if !File.exist?(t) || File.mtime(t) < File.mtime(f) || File.size(t) != File.size(f)
    end
  end
end
