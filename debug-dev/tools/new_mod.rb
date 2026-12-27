# Starts a new mod: makes the script from a template and adds it everywhere
# it has to be (config.rb, the Mod Menu, the README, ...).
#
#   ruby tools/new_mod.rb QuickSave "Quick Save" "Saves the game from anywhere." --group Tools
#       --group G    Cheats, Story, Battle, Map or Tools: its page in the Mod Menu
#       --key K      a letter or F1-F12 that opens its screen (makes one to start from)
#       --off        starts switched off with the Mod Menu (Cheats and Story always do)
#
#   ruby tools/new_mod.rb --check       has every mod been added everywhere?
#   ruby tools/new_mod.rb --keys        which hotkeys are taken
#
# Afterwards: write the mod, finish its line in the README, add a test, and run
# build_pack.rb.
require_relative '../config'

module Repo
  README   = File.expand_path('../README.md', Cfg::ROOT)
  CONFIG   = File.join(Cfg::ROOT, 'config.rb')
  DEV      = File.join(Cfg::ROOT, 'README.md')
  NO_ENTRY = %w[ModMenu PickupFix]      # not in the Mod Menu
  SECTIONS = { 'Cheats' => 'Cheats', 'Story' => 'Story', 'Battle' => 'Display', 'Map' => 'Exploring', 'Tools' => 'Tools' }   # menu page => README heading
  LINE     = '#' + '=' * 78

  def self.read(f); File.read(f, encoding: 'UTF-8').gsub("\r\n", "\n"); end
  def self.mod(name); read(Cfg.mod(name)); end

  # Changes one place in a file; says so when it isn't there.
  def self.edit(file, from, to)
    s = read(file)
    raise "#{File.basename(file)}: can't find the place for it (#{from.inspect[0, 60]})" unless s =~ from
    File.binwrite(file, s.sub(from) { $~.pre_match.nil? ? '' : to.call($~) })
    puts "  #{File.basename(file)}"
  end

  # [mod, key text, with Shift?] of every hotkey
  def self.keys
    menu = mod('ModMenu')[/HOTKEYS = \{.*?\n  \}/m]
    menu.scan(/"([^"]+)"\s*=> \[:(\w+),\s*:(\w+),\s*(true|false)\]/).map do |label, file, const, shift|
      v = mod(file)[/^\s*#{const}\s*=\s*(\S+)/, 1] or next [label, nil, shift == 'true']
      n = v.start_with?(':') ? nil : Integer(v)
      [label, n.nil? ? v[1..-1] : n.between?(0x70, 0x7B) ? "F#{n - 0x6F}" : n.chr, shift == 'true']
    end + [['Mod Menu', 'M', false], ['Borderless Fullscreen', 'F5', false], ['Loadouts: list', 'T', true]]
  end

  #--- Is everything everywhere?
  def self.problems
    bad    = []
    readme = read(README)
    menu   = mod('ModMenu')
    files  = Dir[File.join(Cfg::MODS, '*.rb')].map { |f| File.basename(f, '.rb') }.sort
    names  = Hash[Cfg::SLOTS.map { |label, f| [f, label] }]
    (files - names.keys).each { |f| bad << "#{f}: not in debug-dev/config.rb (SLOTS)" }
    (names.keys - files).each { |f| bad << "#{f}: in config.rb, but there's no scripts/#{f}.rb" }
    bad << "config.rb: Mod Menu has to be the last one" unless Cfg::SLOTS.last[1] == 'ModMenu'
    count = readme[/\*\*(\d+) scripts\*\*/, 1].to_i
    bad << "README: says #{count} scripts, there are #{files.size}" unless count == files.size
    off    = menu[/DEFAULT_OFF = \[(.*?)\]/m, 1].scan(/:(\w+)/).flatten
    polled = menu[/^\[:ItemGiver,.*?\]\.each/m].scan(/:(\w+)/).flatten
    groups = Hash[menu[/GROUPS = \[\n.*?\n  \]/m].scan(/\["(\w+)",\s*\[(.*?)\]\]/m).map { |g, l| [g, l.scan(/"([^"]+)"/).flatten] }]
    blocks = mod('MessageBacklog')[/BACKLOG_BLOCKS = %w\[(.*?)\]/m, 1].split
    table  = readme[/^## Hotkeys.*?(?=^## )/m]
    keys   = keys()
    (files & names.keys).each do |f|
      src, label = mod(f), names[f]
      bad << "#{f}: the module isn't called #{f}" unless src =~ /^module #{f}$/
      bad << "#{f}: no install notes at the top" unless src =~ /^#\s+INSTALL$/
      bad << "#{f}: no line in the README" unless readme.include?("](scripts/#{f}.rb)")
      next if NO_ENTRY.include?(f)
      bad << "#{f}: no row in the Mod Menu" unless menu.include?("\"#{label}\", \"") || menu.include?("\"#{label}\",\n")
      in_ = groups.select { |_, l| l.include?(label) }.keys
      bad << "#{f}: in #{in_.empty? ? 'no group' : in_.join(' and ')} of the Mod Menu" unless in_.size == 1
      const = src[/^\s*(OPEN_KEY|SWAP_KEY|TOGGLE_KEY)\s*=/, 1]
      if const
        bad << "#{f}: its hotkey isn't in the Mod Menu's HOTKEYS" unless keys.any? { |l, _, _| l == label }
        bad << "#{f}: not in the README's hotkey table" unless table.include?(label)
        bad << "#{f}: the Mod Menu's \"Hotkeys\" switch doesn't stop its key" if src.include?('def self.poll_key') && src !~ /def self\.toggle/ && !polled.include?(f)
      end
      bad << "#{f}: opens a screen, but isn't in MessageBacklog's BACKLOG_BLOCKS" if const == 'OPEN_KEY' && src =~ /^class Scene_\w+ < Scene_MenuBase/ && f != 'MessageBacklog' && !blocks.include?(f)
      bad << "#{f}: ENABLED is false in the script" if src =~ /^\s*ENABLED\s*=\s*false/
      cheat = groups['Cheats'].include?(label) || (menu[/STORY_MODS = \[(.*?)\]/m, 1].include?("\"#{label}\""))
      bad << "#{f}: a cheat or Story mod that starts switched on (DEFAULT_OFF)" if cheat && src =~ /^\s*ENABLED\s*=/ && !off.include?(f)
    end
    keys.reject { |_, k, _| k.nil? }.group_by { |_, k, s| [k, s] }.each { |(k, s), l| bad << "#{l.map(&:first).join(' and ')} have the same key: #{'Shift+' if s}#{k}" if l.size > 1 }
    dev = read(DEV)
    Dir[File.join(Cfg::ROOT, 'emu', '*_test.rb')].map { |t| File.basename(t) }.sort.each { |t| bad << "#{t}: not in debug-dev/README.md" unless dev.include?("`#{t}`") }
    Dir[File.join(Cfg::ROOT, 'tools', '*.rb')].map { |t| File.basename(t) }.sort.each { |t| bad << "tools/#{t}: not in debug-dev/README.md" unless dev.include?(t) || t == 'tables.rb' }
    bad
  end

  #--- A new one
  def self.add(file, label, what, group, key, off)
    raise "The first name has to look like QuickSave" unless file =~ /\A[A-Z][A-Za-z0-9]+\z/
    raise "There already is a #{file}.rb" if File.exist?(Cfg.mod(file))
    raise "--group has to be one of #{SECTIONS.keys.join(', ')}" unless SECTIONS.key?(group)
    raise "Another mod is called #{label}" if Cfg::SLOT_NAMES.include?(label)
    raise "The description is #{what.size} letters; the Mod Menu has room for about 52" if what.size > 52
    key = key.upcase if key
    raise "The key has to be a letter or F1 to F12" if key && key !~ /\A([A-Z]|F([1-9]|1[0-2]))\z/
    taken = key && keys.find { |_, k, s| k == key && !s }
    raise "#{key} is taken by #{taken[0]}" if taken
    raise "#{key} is one of the game's own keys" if key && %w[A S D Q W X Z C F12].include?(key)
    off ||= %w[Cheats Story].include?(group) && !key
    screen = !key.nil?
    raise "--off is for mods without a screen" if off && screen

    File.binwrite(Cfg.mod(file), template(file, label, what, key))
    puts "  #{file}.rb"
    menu = Cfg.mod('ModMenu')
    edit(CONFIG, /^    \['Mod Menu', 'ModMenu'\],/, lambda { |m| "    ['#{label}', '#{file}'],\n#{m[0]}" })
    edit(menu, /(\["#{group}",\s*\[.*?)\]\]/m, lambda { |m| "#{m[1]},\n                \"#{label}\"]]" })
    if screen
      edit(menu, /^    l\.each \{ \|e\| e\.key = hotkey_text/, lambda { |m| <<-R + m[0] })
    if mod(:#{file}) && defined?(Scene_#{file})
      l << Entry.new("#{label}", "#{what}", nil, nil, [],
                     lambda { SceneManager.goto(Scene_#{file}); true })
    else
      missing(l, "#{label}", "#{file}")
    end

      R
      edit(menu, /(HOTKEYS = \{.*?)\n  \}/m, lambda { |m| "#{m[1]}\n    #{"\"#{label}\"".ljust(18)} => [:#{file}, :OPEN_KEY, false],\n  }" })
      edit(menu, /^(\[:ItemGiver,.*?)\]\.each/m, lambda { |m| "#{m[1]},\n :#{file}].each" })
      edit(Cfg.mod('MessageBacklog'), /(BACKLOG_BLOCKS = %w\[.*?)\]/m, lambda { |m| "#{m[1]} #{file}]" })
      edit(README, /^\| \*\*M\*\* \| Mod Menu/, lambda { |m| "| **#{key}** | #{label} | — |\n#{m[0]}" })
    else
      edit(menu, /^    setting_mod\(l, :BorderlessFullscreen/, lambda { |m| "    setting_mod(l, :#{file}, \"#{label}\", \"#{what}\")\n\n#{m[0]}" })
      edit(menu, /(DEFAULT_OFF = \[.*?)\]/m, lambda { |m| "#{m[1]}, :#{file}]" }) if off
      list = { 'Cheats' => 'CHEATS', 'Story' => 'STORY_MODS' }[group]
      edit(menu, /(\b#{list}\s*= \[.*?)\]/m, lambda { |m| "#{m[1]},\n                \"#{label}\"]" }) if off && list
      edit(README, /\*\*Keep Souls, Always Escape/, lambda { |_| "**#{label}, Keep Souls, Always Escape" }) if off && group != 'Story'
    end
    edit(README, /\*\*(\d+) scripts\*\*/, lambda { |m| "**#{m[1].to_i + 1} scripts**" })
    edit(README, /^### #{SECTIONS[group]}\n\n.*?\n(?=\n)/m, lambda { |m| "#{m[0]}| [#{label}](scripts/#{file}.rb)#{" · #{key}" if key} | #{what} | — |\n" })
  end

  def self.template(file, label, what, key)
    low = file.downcase
    code = key && (key =~ /\AF\d/ ? 0x6F + key[1..-1].to_i : key.ord)
    s = <<-R
#{LINE}
#{"# ** #{label}".ljust(44)}BLACK SOULS mod (VX Ace)
#{LINE}
#
#  WHAT IT DOES
#    #{key ? "Press #{key} on the map. " : ''}#{what}
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#{LINE}

module #{file}
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  #{key ? format('OPEN_KEY = 0x%02X   # opens it (Windows key code); 0x%02X = %s', code, code, key) : 'ENABLED = true   # false = this script does nothing'}

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end
    R
    return s + <<-R unless key
end

# What the game does goes here, like this:
#
# class Game_Party < Game_Unit
#   alias #{low}_gain_gold gain_gold
#   def gain_gold(amount)
#     #{low}_gain_gold(#{file}.opt(:ENABLED) ? amount * 2 : amount)
#   end
# end
    R
    s + <<-R

  #--------------------------------------------------------------------------
  # * Hotkey (only while the game window is focused)
  #--------------------------------------------------------------------------
  GetAsyncKeyState    = Win32API.new('user32', 'GetAsyncKeyState', 'i', 'i')
  GetForegroundWindow = Win32API.new('user32', 'GetForegroundWindow', '', 'i')
  GAME_HWND = Win32API.new('user32', 'FindWindowA', 'pp', 'i').call('RGSS Player', 0)

  def self.poll_key
    down = (GetAsyncKeyState.call(OPEN_KEY) & 0x8000) != 0
    down &&= [0x10, 0x11, 0x12].all? { |k| (GetAsyncKeyState.call(k) & 0x8000) == 0 }   # not with Shift, Ctrl or Alt
    down &&= (GAME_HWND == 0 || GetForegroundWindow.call == GAME_HWND)
    @requested = true if down && !@was_down && SceneManager.scene.is_a?(Scene_Map)
    @was_down = down
  end

  def self.requested?;    @requested;         end
  def self.clear_request; @requested = false; end
end

#{LINE}
# ** Screen
#{LINE}
class Window_#{file} < Window_Selectable
  def initialize(y, height)
    @rows = ["First line", "Second line"]
    super(0, y, Graphics.width, height)
    refresh
    select(0)
    activate
  end

  def item_max; @rows ? @rows.size : 0; end

  def draw_item(i)
    draw_text(item_rect_for_text(i), @rows[i])
  end
end

class Scene_#{file} < Scene_MenuBase
  def start
    super
    @help_window = Window_Help.new(1)
    @help_window.viewport = @viewport
    @help_window.set_text("Enter: choose   Esc: close")
    y = @help_window.height
    @list_window = Window_#{file}.new(y, Graphics.height - y)
    @list_window.viewport = @viewport
    @list_window.set_handler(:ok,     method(:on_ok))
    @list_window.set_handler(:cancel, method(:return_scene))
  end

  def on_ok
    @list_window.activate
  end
end

#{LINE}
# ** Hotkey
#{LINE}
class << Input
  alias #{low}_update update
  def update
    #{low}_update
    #{file}.poll_key rescue nil
  end
end

class Scene_Map < Scene_Base
  alias #{low}_update update
  def update
    #{low}_update
    #{low}_check_open
  end

  def #{low}_check_open
    return unless #{file}.requested?
    if scene_changing? || $game_map.interpreter.running? || $game_message.visible
      #{file}.clear_request
      return
    end
    return if $game_player.moving?
    #{file}.clear_request
    Sound.play_ok
    SceneManager.call(Scene_#{file})
  end
end
    R
  end
end

if __FILE__ == $0
  $stdout.set_encoding('UTF-8')
  args = ARGV.dup
  take = lambda { |name| i = args.index(name); i && args.slice!(i, 2)[1] }
  if args.delete('--check')
    bad = Repo.problems
    puts bad.empty? ? "Every mod is everywhere it has to be." : bad
    exit bad.empty? ? 0 : 1
  elsif args.delete('--keys')
    puts Repo.keys.sort_by { |_, k, s| [k.to_s.size, k.to_s, s ? 1 : 0] }.map { |l, k, s| "#{((s ? 'Shift+' : '') + k.to_s).ljust(10)} #{l}" }
    exit
  end
  group, key, off = take['--group'], take['--key'], !args.delete('--off').nil?
  abort File.readlines(__FILE__, encoding: 'UTF-8')[0, 14].map { |l| l.sub(/\A# ?/, '') }.join unless args.size == 3 && group
  begin
    Repo.add(args[0], args[1], args[2], group, key, off)
  rescue RuntimeError => e
    abort e.message
  end
  puts "Added. Next: write scripts/#{args[0]}.rb, finish its line in the README, add a test, run build_pack.rb."
end
