# Do the tests notice when a mod is wrong? Breaks a mod in small ways, one at
# a time, and runs its tests on each broken copy. Your scripts aren't touched.
#
#   ruby tools/break_test.rb TurnOrder          10 ways to break it
#   ruby tools/break_test.rb TurnOrder -n 40    40 ways
#   ruby tools/break_test.rb                    3 ways for every mod (takes a while)
#       --seed 7     other ways
#       -j 4         this many at a time (default: one per CPU core)
#
# "MISSED" means that no test noticed. That's either a test worth writing, or a
# change that doesn't matter, like where some text is drawn. Look before you
# decide.
require_relative '../config'
require 'etc'
require 'fileutils'
require 'open3'
require 'ripper'
require 'timeout'

take  = lambda { |name, default| i = ARGV.index(name); i ? ARGV.slice!(i, 2)[1].to_i : default }
SEED  = take['--seed', 1]
JOBS  = [take['-j', Etc.nprocessors], 1].max
WAYS  = take['-n', ARGV.empty? ? 3 : 10]
LIMIT = 90          # seconds; a test that takes longer hangs, which counts as noticed
names = ARGV.empty? ? Cfg::SLOTS.map { |_, f| f } : ARGV.map { |f| File.basename(f, '.rb') }
names.each { |n| abort "There's no #{n}.rb" unless File.exist?(Cfg.mod(n)) }
EMU   = File.join(Cfg::ROOT, 'emu')
Cfg.prepare_work

SWAPS = { '==' => '!=', '!=' => '==', '>' => '<=', '<' => '>=', '>=' => '<', '<=' => '>', '&&' => '||', '||' => '&&',
          'true' => 'false', 'false' => 'true', '+' => '-', '-' => '+', 'min' => 'max', 'max' => 'min' }
KINDS = [:on_op, :on_kw, :on_ident]

# [line, column, old, new] for everything inside a method that can be turned round.
def ways(src)
  depth_at = {}
  inside = false
  src.lines.each_with_index do |l, i|
    inside = l[/\A\s*/].size if l =~ /\A\s*def\s/ && !inside
    depth_at[i + 1] = inside ? true : false
    inside = false if inside && l =~ /\A\s{#{inside}}end\b/ || (inside && l =~ /\A\s{#{inside}}def\s.*\bend\s*(#.*)?$/)
  end
  Ripper.lex(src).map do |(line, col), kind, text, _|
    next unless KINDS.include?(kind) && SWAPS.key?(text) && depth_at[line]
    code = src.lines[line - 1]
    # Where things are drawn and which colour they have is for the eye, not for a test.
    next if code =~ /draw_text|fill_rect|Color\.new|rect\.|draw_icon|\bsuper\(|contents\.|\.(x|y|z|width|height|opacity)\b/
    next if text =~ /\A[+-]\z/ && code[col - 1] != ' '   # -1, not a - 1
    [line, col, text, SWAPS[text]]
  end.compact
end

def broken(src, way)
  line, col, old, new = way
  lines = src.lines
  bytes = lines[line - 1].b
  bytes[col, old.bytesize] = new
  lines[line - 1] = bytes.force_encoding('UTF-8')
  lines.join
end

# The tests that mention a mod, the quickest first.
TOOK = Hash[(File.readlines(File.join(Cfg::ROOT, 'work', 'times.txt'), encoding: 'UTF-8', chomp: true) rescue []).map { |l| t, n = l.split(' ', 2); [n, t.to_f] }]
def tests_for(name)
  mine = Dir[File.join(EMU, '*_test.rb')].select { |f| s = File.read(f, encoding: 'UTF-8'); s =~ /\b#{name}\b|Scene_#{name}\b/ }.map { |f| File.basename(f) }
  mine = mine.sort_by { |t| TOOK[File.basename(t, '.rb')] || 5 }
  [['standalone.rb', Cfg.mod(name)]] + (mine + %w[keys_test.rb layout_test.rb]).uniq.map { |t| [t] }
end

GROUP = Gem.win_platform? ? {} : { pgroup: true }   # so a test that hangs can be stopped with everything it started
def run(test, mods, work)
  env = { 'BS_MODS' => mods, 'BS_WORK' => work, 'BS_GAME' => Cfg::GAME }
  out = ''
  Open3.popen2e(env, 'ruby', '-W0', *test, chdir: EMU, **GROUP) do |_, io, thread|
    begin
      Timeout.timeout(LIMIT) { out = io.read; thread.value }
    rescue Timeout::Error
      Gem.win_platform? ? system("taskkill /F /T /PID #{thread.pid} >NUL 2>&1") : (Process.kill('KILL', -thread.pid) rescue nil)
      return 'it hangs'
    end
    out = out.force_encoding('UTF-8').scrub
    fail = out.lines.find { |l| l =~ /^\s*FAIL\b/ }
    return fail.strip.sub(/\AFAIL\s*/, '')[0, 70] if fail
    return "it crashes: #{out[/^.*\(\w*(?:Error|Exception|Stuck)\).*$/].to_s.strip[0, 60]}" unless thread.value.success?
  end
  nil
end

BASE = File.join(Cfg::ROOT, 'work', 'broken')
jobs = Queue.new
names.each do |name|
  src  = File.read(Cfg.mod(name), encoding: 'UTF-8')
  pick = ways(src).shuffle(random: Random.new(SEED)).first(WAYS)
  pick.each { |w| jobs << [name, src, w] }
  puts "#{name}: nothing to turn round" if pick.empty?
end
# A test that fails without any help can't tell anything.
clean = File.join(BASE, 'clean')
FileUtils.mkdir_p(clean)
fine = names.map { |n| tests_for(n) }.flatten(1).uniq
sick = fine.map { |t| [t, run(t, Cfg::MODS, clean)] }.select { |_, e| e }
abort "These have to pass first:\n" + sick.map { |t, e| "  #{File.basename(t[0], '.rb')}: #{e}" }.join("\n") unless sick.empty?
total, missed, lock = jobs.size, [], Mutex.new
puts "#{total} breaks, #{JOBS} at a time"
JOBS.times.map do |j|
  Thread.new do
    mods, work = File.join(BASE, "mods#{j}"), File.join(BASE, "work#{j}")
    FileUtils.rm_rf(mods)
    FileUtils.mkdir_p([mods, work])
    Dir[File.join(Cfg::MODS, '*.rb')].each { |f| FileUtils.cp(f, mods) }
    while (name, src, way = (jobs.pop(true) rescue nil))
      file = File.join(mods, name + '.rb')
      File.binwrite(file, broken(src, way))
      found = nil
      test = tests_for(name).find do |t|
        t = [t[0], file] if t[1]
        found = run(t, mods, work)
      end
      File.binwrite(file, src)
      line = "#{name}.rb, line #{way[0]}: #{way[2]} -> #{way[3]}   #{src.lines[way[0] - 1].strip[0, 90]}"
      lock.synchronize do
        puts found ? "ok      #{line}\n          #{File.basename(test[0], '.rb')}: #{found}" : "MISSED  #{line}"
        $stdout.flush
        missed << line unless found
      end
    end
  end
end.each(&:join)
FileUtils.rm_rf(BASE)
puts "\nThe tests noticed #{total - missed.size} of #{total}.", missed.empty? ? '' : "Missed:", missed.sort
