# The game's own scripts, evaluated once per process. harness.rb requires
# this; run_all.rb requires it too before starting the tests, so on systems
# with fork every test starts from an already-loaded game (each one still
# gets its own copy, and still loads its mods and the data itself).
require_relative '../config'
Cfg.prepare_work
require_relative 'full_stub'
require 'zlib'
$KEYS_DOWN = []
class Win32API
  def initialize(dll, fn, *a); @fn = fn; end
  def call(*a)
    return (($KEYS_DOWN.include?(a[0])) ? 0x8000 : 0) if @fn == 'GetAsyncKeyState'
    0
  end
end
# The game's scripts, compiled: [[number, compiled script (or [error])], ...].
# Kept in work\ and made again when the game's scripts, this list of mods or
# Ruby itself change. Compiling them was most of the time a test took to start.
def compiled_scripts
  orig = Cfg::ORIG
  key  = [RUBY_DESCRIPTION, orig, File.size(orig), File.mtime(orig).to_f, Cfg::SLOT_NAMES]
  file = File.join(Cfg::ROOT, 'work', 'scripts.compiled')
  kept = Marshal.load(File.binread(file)) rescue nil
  return kept[1] if kept && kept[0] == key
  list = []
  Marshal.load(File.binread(orig)).each_with_index do |(_, name, code), i|
    name = name.force_encoding('UTF-8')
    next if name == 'Main' || Cfg::SLOT_NAMES.include?(name)
    begin
      list << [i, RubyVM::InstructionSequence.compile(Zlib::Inflate.inflate(code).force_encoding('UTF-8'), "#{i}:#{name}", "#{i}:#{name}").to_binary]
    rescue SyntaxError => e
      list << [i, [e.message]]
    end
  end
  # Written under another name first, so a test starting right now never sees half a file.
  part = "#{file}.#{Process.pid}"
  File.binwrite(part, Marshal.dump([key, list]))
  File.rename(part, file) rescue nil
  list
end

$GAME_SCRIPT_ERRORS = []
Dir.chdir(Cfg::WORK) do
  compiled_scripts.each do |i, code|
    begin
      code.is_a?(String) ? RubyVM::InstructionSequence.load_from_binary(code).eval : raise(code[0])
    rescue Exception => e
      $GAME_SCRIPT_ERRORS << i
    end
  end
end
