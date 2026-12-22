# Build the ready-to-use Scripts.rvdata2: the game's own scripts with every
# mod inserted directly above Main (Mod Menu last).
#
#   ruby tools/build_pack.rb                  -> writes ..\Scripts.rvdata2
#   ruby tools/build_pack.rb OUT.rvdata2      -> writes that file
#
# Mods already in the game's script list are replaced, not added twice.
require_relative '../config'
require 'zlib'
out  = ARGV[0] || Cfg::PACK
utf  = lambda { |s| s.dup.force_encoding('UTF-8') }
list = Marshal.load(File.binread(Cfg::ORIG)).reject { |e| Cfg::SLOT_NAMES.include?(utf[e[1]]) }
main = list.rindex { |e| utf[e[1]] == 'Main' } or abort 'no Main script found'
mods = Cfg::SLOTS.each_with_index.map do |(slot, file), i|
  code = File.read(Cfg.mod(file), encoding: 'UTF-8').gsub("\r\n", "\n").gsub("\n", "\r\n")   # the editor's line endings
  [90_000_001 + i, slot.dup, Zlib::Deflate.deflate(code).force_encoding("UTF-8")]   # as the editor stores it
end
list.insert(main, *mods)
File.binwrite(out, Marshal.dump(list))
puts "#{File.basename(out)}: #{list.size - mods.size} game scripts + #{mods.size} mods"
