# Writes the game's events and database as text, to search or read.
# Only reads your game; the text goes to work\dump.
#
#   ruby tools/dump.rb     -> events.txt, database.txt
require_relative '../config'
ARGV.replace([Cfg.mod('GodMode')])
require_relative '../emu/harness'
require 'fileutils'
OUT = File.join(Cfg::ROOT, 'work', 'dump')
FileUtils.mkdir_p(OUT)

def show(x)
  case x
  when String then x
  when Array  then "[#{x.map { |v| show(v) }.join(', ')}]"
  when Color, Tone then x.class.name
  else
    return x.inspect unless x.class.name =~ /RPG/
    "#{x.class.name.sub('RPG::', '')}(#{x.instance_variables.map { |v| "#{v.to_s.sub('@', '')}=#{show(x.instance_variable_get(v))}" }.join(', ')})"
  end
end

def list(f, commands, where)
  commands.each { |c| f.puts "#{where} #{'  ' * c.indent}#{c.code}: #{c.parameters.map { |x| show(x) }.join(' | ')}" unless c.code == 0 }
end

def conditions(c)
  l = []
  l << "switch #{c.switch1_id}" if c.switch1_valid
  l << "switch #{c.switch2_id}" if c.switch2_valid
  l << "variable #{c.variable_id} >= #{c.variable_value}" if c.variable_valid
  l << "self switch #{c.self_switch_ch}" if c.self_switch_valid
  l << "item #{c.item_id}" if c.item_valid
  l << "actor #{c.actor_id}" if c.actor_valid
  l.empty? ? 'always' : l.join(' and ')
end

File.open(File.join(OUT, 'events.txt'), 'w:UTF-8') do |f|
  $data_common_events.compact.each do |c|
    f.puts "=== CE#{c.id} #{c.name} (trigger #{c.trigger}, switch #{c.switch_id})"
    list(f, c.list, "CE#{c.id}")
  end
  Dir[File.join(Cfg::DATA_COPY, 'Map[0-9]*.rvdata2')].sort.each do |file|
    id  = file[/\d+(?=\.)/].to_i
    map = load_data(file)
    f.puts "##### Map #{id} #{map.display_name} #{map.width}x#{map.height}"
    map.events.sort.each do |i, e|
      e.pages.each_with_index do |p, n|
        f.puts "=== M#{id} E#{i} page #{n + 1} at (#{e.x},#{e.y}) in #{map.display_name}: #{conditions(p.condition)}, trigger #{p.trigger}, graphic #{p.graphic.character_name}"
        list(f, p.list, "M#{id}E#{i}")
      end
    end
  end
end

File.open(File.join(OUT, 'database.txt'), 'w:UTF-8') do |f|
  { 'Item' => $data_items, 'Weapon' => $data_weapons, 'Armor' => $data_armors, 'Skill' => $data_skills,
    'State' => $data_states, 'Enemy' => $data_enemies, 'Actor' => $data_actors }.each do |kind, all|
    all.compact.each do |x|
      next if x.name.empty?
      more = []
      more << "price #{x.price}" if x.respond_to?(:price)
      more << "HP #{x.params[0]}, souls #{x.gold}" if kind == 'Enemy'
      more << x.description.to_s.gsub(/\s+/, ' ') if x.respond_to?(:description)
      more << x.note.to_s.gsub(/\s+/, ' ')
      f.puts "#{kind} #{x.id} #{x.name} | #{more.reject(&:empty?).join(' | ')}"
    end
  end
  $data_troops.compact.each { |t| f.puts "Troop #{t.id} #{t.members.map { |m| $data_enemies[m.enemy_id].name }.join(', ')}" unless t.members.empty? }
  $data_system.switches.each_with_index  { |n, i| f.puts "Switch #{i} #{n}" unless n.to_s.empty? }
  $data_system.variables.each_with_index { |n, i| f.puts "Variable #{i} #{n}" unless n.to_s.empty? }
end
puts "Written to #{OUT}"
