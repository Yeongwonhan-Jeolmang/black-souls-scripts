# Is every mod inside Scripts.rvdata2 the same as its .rb file?
#
#   ruby tools/check_pack.rb                  -> checks ..\Scripts.rvdata2
#   ruby tools/check_pack.rb some.rvdata2     -> checks that pack
#
# Run it before pushing: a pack that wasn't rebuilt after a script changed
# still installs the old version.
require_relative '../config'
require 'zlib'
pack_file = ARGV[0] || Cfg::PACK
mods = Cfg::MODS
pack = Marshal.load(File.binread(pack_file))
bad = 0
checked = 0
Cfg::SLOTS.each do |slot, file|
  f = File.join(mods, file + '.rb')
  next puts("  no file:     #{file}.rb") unless File.exist?(f)
  checked += 1
  e = pack.find { |x| x[1].dup.force_encoding('UTF-8') == slot }
  if e.nil?
    bad += 1
    puts "  not in pack: #{slot}"
  elsif Zlib::Inflate.inflate(e[2]).force_encoding('UTF-8').gsub("\r\n", "\n") != File.read(f, encoding: 'UTF-8').gsub("\r\n", "\n")
    bad += 1
    puts "  out of date: #{slot}  (pack differs from #{file}.rb)"
  end
end
if ARGV.empty?     # The Eclipse has its own
  own = Marshal.load(File.binread(File.join(Cfg::ECLIPSE, 'Scripts.rvdata2'))).select { |x| x[1].dup.force_encoding('UTF-8') == 'The Eclipse' }
  same = own.size == 1 && Zlib::Inflate.inflate(own[0][2]).force_encoding('UTF-8').gsub("\r\n", "\n") == File.read(File.join(Cfg::ECLIPSE, 'TheEclipse.rb'), encoding: 'UTF-8').gsub("\r\n", "\n")
  (bad += 1; puts "  out of date: the-eclipse/Scripts.rvdata2") unless same
end
names = pack.map { |x| x[1].dup.force_encoding('UTF-8') }
dupes = Cfg::SLOT_NAMES.select { |n| names.count(n) > 1 }
dupes.each { |n| bad += 1; puts "  twice:       #{n}" }
puts bad == 0 ? "#{checked} mods checked: the pack matches the files." : "#{bad} problem(s) in #{File.basename(pack_file)}."
exit(bad == 0 ? 0 : 1)
