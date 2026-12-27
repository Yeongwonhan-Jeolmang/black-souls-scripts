# Who defines or changes a method? Looks through the game's scripts and the
# mods in the order the game loads them.
#
#   ruby tools/lookup.rb make_damage_value       a method, wherever it is
#   ruby tools/lookup.rb Game_Battler#item_apply a method of one class
#   ruby tools/lookup.rb Scene_Battle            everything in a class that more than one script changes
#   ruby tools/lookup.rb -c Game_Actor#hp=       the same as a method, with the code of each version
#   ruby tools/lookup.rb -u change_equip         where it's used
#   ruby tools/lookup.rb --mods                  every method that two or more mods change
#
# "new" = the first to define it. "adds to" = keeps what was there (alias or
# super). "REPLACES" = what was there before is gone.
require_relative '../config'
require 'ripper'
require 'zlib'

module Lookup
  # script, line, last line, class, method, how (:def, :class_def), kind
  Entry = Struct.new(:script, :mod, :line, :last, :owner, :name, :keeps, :source) do
    def full; "#{owner}#{name}"; end
  end
  Script = Struct.new(:label, :mod, :lines)

  def self.scripts
    @scripts ||= begin
      game = Marshal.load(File.binread(Cfg::ORIG)).each_with_index.map do |(_, name, code), i|
        name = name.dup.force_encoding('UTF-8')
        next if Cfg::SLOT_NAMES.include?(name)
        Script.new(format('%03d %s', i, name.empty? ? '(no name)' : name), false, Zlib::Inflate.inflate(code).force_encoding('UTF-8').scrub.gsub("\r\n", "\n").lines.map(&:chomp))
      end
      mods = Cfg::SLOTS.map { |_, f| f }.select { |f| File.exist?(Cfg.mod(f)) }.map { |f| Script.new("#{f}.rb", true, File.readlines(Cfg.mod(f), encoding: 'UTF-8', chomp: true)) }
      game.compact + mods
    end
  end

  def self.entries
    @entries ||= scripts.map { |s| read(s) }.flatten
  end

  # The methods in one script. An alias of the old version, or a super, means
  # that what was there is kept.
  def self.read(script)
    tree = Ripper.sexp(script.lines.join("\n")) or return []
    @script, @found, @aliases = script, [], []
    walk(tree, [], false)
    @found.each do |e|
      body = script.lines[e.line - 1..e.last - 1].join("\n")
      old  = @aliases.select { |owner, _, from| owner == e.owner && from == e.name }.map { |_, to, _| to }
      e.keeps = old.any? { |n| body.include?(n) } || body =~ /\bsuper\b/ ? true : false
    end
    @found
  end

  def self.const(node)
    return nil unless node.is_a?(Array)
    case node[0]
    when :const_ref, :var_ref, :top_const_ref then node[1][1]
    when :const_path_ref then "#{const(node[1])}::#{node[2][1]}"
    when :@const then node[1]
    end
  end

  def self.word(node)
    node = node[1] while node.is_a?(Array) && [:symbol_literal, :symbol, :dyna_symbol, :fcall, :vcall, :var_ref].include?(node[0])
    node.is_a?(Array) && node[1].is_a?(String) ? node[1] : nil
  end

  def self.walk(node, inside, self_class)
    return unless node.is_a?(Array)
    case node[0]
    when :class, :module
      name = const(node[1])
      return node[(node[0] == :class ? 3 : 2)..-1].each { |n| walk(n, inside + [name], false) }
    when :sclass
      name = const(node[1])      # class << self, or class << Input
      return walk(node[2], name ? [name] : inside, true)
    when :def then add(node[1], inside, self_class)
    when :defs then add(node[3], inside, true)
    when :alias
      @aliases << [owner(inside, self_class), word(node[1]), word(node[2])]
    when :command
      names = strings(node[2]) if word(node[1]) == 'alias_method'
      @aliases << [owner(inside, self_class), names[0], names[1]] if names && names.size > 1
    end
    node.each { |n| walk(n, inside, self_class) if n.is_a?(Array) }
  end

  def self.strings(node)
    return [] unless node.is_a?(Array)
    return [node[1]] if [:@ident, :@const, :@tstring_content].include?(node[0])
    node.map { |n| strings(n) }.flatten
  end

  def self.owner(inside, self_class); inside.empty? ? '' : inside.join('::') + (self_class ? '.' : '#'); end

  def self.add(name, inside, self_class)
    line = name[2][0]
    @found << Entry.new(@script.label, @script.mod, line, last_line(line), owner(inside, self_class), name[1], false)
  end

  # To the "end" that lines up with the def.
  def self.last_line(line)
    lines  = @script.lines
    return line if lines[line - 1] =~ /;\s*end\b|\bend\s*(#.*)?$/
    indent = lines[line - 1][/\A\s*/]
    (line...lines.size).find { |i| lines[i] =~ /\A#{Regexp.escape(indent)}end\b/ }.to_i + 1
  end

  def self.kinds(list)
    list.each_with_index.map { |e, i| i == 0 ? 'new' : e.keeps ? 'adds to' : 'REPLACES' }
  end

  def self.show(full, list, code = false)
    puts full
    list.zip(kinds(list)).each do |e, kind|
      puts "  #{kind.ljust(9)} #{e.script}, line #{e.line}"
      puts scripts.find { |s| s.label == e.script }.lines[e.line - 1..e.last - 1].map { |l| '      | ' + l }, '' if code
    end
  end

  # { "Class#method" => [entries of two or more mods] }
  def self.shared_by_mods
    entries.group_by(&:full).select { |_, l| l.select(&:mod).map(&:script).uniq.size > 1 }
  end
end

if __FILE__ == $0
  $stdout.set_encoding('UTF-8')
  flags, words = ARGV.partition { |a| a.start_with?('-') }
  if flags.include?('--mods')
    all = Lookup.shared_by_mods
    all.sort.each { |full, l| Lookup.show(full, l) }
    bad = all.select { |_, l| l.each_cons(2).any? { |a, b| a.mod && b.mod && a.script != b.script && !b.keeps } }
    puts "\n#{all.size} methods are changed by two or more mods.", bad.empty? ? "None of them throws another mod's version away." : "THROWN AWAY: #{bad.keys.join(', ')}"
    exit bad.empty? ? 0 : 1
  end
  abort File.readlines(__FILE__, encoding: 'UTF-8')[0, 13].map { |l| l.sub(/\A# ?/, '') }.join if words.empty?
  what = words[0].dup.force_encoding('UTF-8')
  if flags.include?('-u')
    n = 0
    Lookup.scripts.each do |s|
      s.lines.each_with_index do |l, i|
        next if l =~ /\A\s*#/ || l !~ /(?<![\w@])#{Regexp.escape(what)}(?![\w?!=])/ || l =~ /\bdef\s+(self\.)?#{Regexp.escape(what)}\b/
        puts "#{s.label}, line #{i + 1}: #{l.strip[0, 140]}"
        n += 1
      end
    end
    abort "Nobody uses #{what}." if n == 0
    exit
  end
  by = Lookup.entries.group_by(&:full)
  if what =~ /\A[A-Z]\w*(::\w+)*\z/ && by.keys.any? { |k| k.start_with?(what + '#', what + '.') }
    mine = by.select { |k, _| k.start_with?(what + '#', what + '.') }
    twice = mine.select { |_, l| l.size > 1 }
    twice.sort.each { |full, l| Lookup.show(full, l) }
    puts "\n#{mine.size} methods, #{twice.size} of them changed by a later script."
  else
    list = by.select { |k, l| k == what || l[0].name == what }
    abort "No method #{what}. Close: #{by.values.map { |l| l[0].name }.uniq.select { |n| n.include?(what) }.first(12).join(', ')}" if list.empty?
    list.sort.each { |full, l| Lookup.show(full, l, flags.include?('-c')) }
  end
end
