# Is every mod everywhere it has to be (config, Mod Menu, READMEs), does no
# mod throw away another's changes, and does the new mod helper work? It makes
# two mods in a copy of the repository and runs the tests that load every mod.
require_relative '../config'
require 'fileutils'
require 'open3'
require_relative '../tools/new_mod'
require_relative '../tools/lookup'
$fail = 0
def check(name, cond); puts "  #{cond ? 'PASS' : 'FAIL'}  #{name}"; $fail += 1 unless cond; end

bad = Repo.problems
check "every mod is everywhere it has to be#{': ' + bad.join('; ') unless bad.empty?}", bad.empty?
lost = Lookup.shared_by_mods.select { |_, l| l.each_cons(2).any? { |a, b| a.mod && b.mod && a.script != b.script && !b.keeps } }
check "no mod throws another one's method away#{': ' + lost.keys.join(', ') unless lost.empty?}", lost.empty?
l = Lookup.entries.group_by(&:full)
check "lookup: item_apply is new once, then added to", (k = Lookup.kinds(l['Game_Battler#item_apply'])) && k[0] == 'new' && l['Game_Battler#item_apply'].size > 1
check "  and knows a method that's replaced", l['Window_SkillList#draw_item_name'] || Lookup.kinds(l.values.max_by { |x| x.reject(&:keeps).size }).include?('REPLACES')

copy = File.join(Cfg::WORK, 'repo copy')
FileUtils.rm_rf(copy); FileUtils.mkdir_p(File.join(copy, 'debug-dev'))
root = File.expand_path('..', Cfg::ROOT)
%w[scripts README.md].each { |f| FileUtils.cp_r(File.join(root, f), copy) }
%w[config.rb README.md emu tools].each { |f| FileUtils.cp_r(File.join(Cfg::ROOT, f), File.join(copy, 'debug-dev')) }
FileUtils.mkdir_p(File.join(copy, 'debug-dev', 'work', 'Data'))
Dir[File.join(Cfg::DATA_COPY, '*')].each { |f| FileUtils.ln_s(f, File.join(copy, 'debug-dev', 'work', 'Data')) rescue FileUtils.cp(f, File.join(copy, 'debug-dev', 'work', 'Data')) }
env = { 'BS_GAME' => Cfg::GAME, 'BS_MODS' => nil, 'BS_WORK' => nil }
run = lambda { |*a| out, st = Open3.capture2e(env, 'ruby', '-W0', *a, chdir: File.join(copy, 'debug-dev')); [out.force_encoding('UTF-8').scrub, st.success?] }
out, ok = run['tools/new_mod.rb', 'DoubleSouls', 'Double Souls', 'Enemies give twice the souls.', '--group', 'Cheats']
check "a cheat is made#{': ' + out unless ok}", ok
out, ok = run['tools/new_mod.rb', 'NotePad', 'Note Pad', 'Write yourself notes.', '--group', 'Tools', '--key', 'P']
check "a tool with a screen is made#{': ' + out unless ok}", ok
out, ok = run['tools/new_mod.rb', '--check']
check "  both are everywhere they have to be#{': ' + out unless ok}", ok
%w[integration.rb partial_test.rb standalone.rb monkey_test.rb layout_test.rb].each do |t|
  out, ok = run["emu/#{t}"]
  check "  #{t} passes with them#{': ' + (out.lines.grep(/FAIL|Error/).first || out.lines.last).to_s.strip[0, 200] unless ok}", ok
end
out, = run['tools/check_ruby19.rb']; check "  and they run on the game's Ruby", out.include?('nothing newer')
{ ['Bad Name', 'X', 'y'] => 'look like', ['TurnOrder', 'X', 'y'] => 'already', ['NewOne', 'Turn Order', 'y'] => 'Another mod' }.each { |a, says| out, ok = run['tools/new_mod.rb', *a, '--group', 'Tools']; check "refused: #{out.strip}", !ok && out.include?(says) }
out, ok = run['tools/new_mod.rb', 'NewOne', 'New One', 'y', '--group', 'Tools', '--key', 'R']; check "refused: #{out.strip}", !ok && out.include?('taken')
out, ok = run['tools/new_mod.rb', '--check']; check "  and nothing was half done", ok
FileUtils.rm_rf(copy)
puts($fail == 0 ? "  => ALL PASSED" : "  => #{$fail} FAILED")
exit($fail == 0 ? 0 : 1)
