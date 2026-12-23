# Searches the text from dump.rb.
#
#   ruby tools/find.rb "ring of"         every line with these words, and which event it's in
#   ruby tools/find.rb switch 53         every event that sets, checks or waits for a switch
#   ruby tools/find.rb variable 34       the same for a variable
#   ruby tools/find.rb item 47           ... or for an item: given, taken, checked
#   ruby tools/find.rb event M27 E42     one whole event
DUMP = File.join(File.expand_path('..', __dir__), 'work', 'dump')
abort "Run dump.rb first." unless File.exist?(File.join(DUMP, 'events.txt'))
abort File.readlines(__FILE__, encoding: 'UTF-8')[0, 7].map { |l| l.sub(/\A# ?/, '') }.join if ARGV.empty?
events = File.readlines(File.join(DUMP, 'events.txt'), encoding: 'UTF-8', chomp: true)
kind, id = ARGV[0].downcase, ARGV[1].to_i

if kind == 'event' && ARGV.size > 1
  name = ARGV[1..-1].join(' ').upcase
  on = false
  events.each { |l| on = l =~ /\A=== #{Regexp.escape(name)}\b/i if l.start_with?('===', '###'); puts l if on }
  exit
end

test =
  if ARGV.size == 2 && id > 0 && %w[switch variable item].include?(kind)
    lambda do |l|
      next l =~ /\b#{kind} #{id}\b/ if l.start_with?('===')
      code, rest = l[/ (\d+): /, 1].to_i, l[/ \d+: (.*)/, 1].to_s.split(' | ')
      n = rest.map(&:to_i)
      case kind
      when 'switch'   then (code == 121 && id.between?(n[0], n[1])) || (code == 111 && rest[0] == '0' && n[1] == id)
      when 'variable' then (code == 122 && id.between?(n[0], n[1])) || (code == 111 && rest[0] == '1' && n[1] == id)
      when 'item'     then (code == 126 && n[0] == id) || (code == 111 && rest[0] == '8' && n[1] == id)
      end
    end
  else
    words = ARGV.join(' ').downcase
    puts File.readlines(File.join(DUMP, 'database.txt'), encoding: 'UTF-8', chomp: true).select { |l| l.downcase.include?(words) }
    lambda { |l| !l.start_with?('===') && l.downcase.include?(words) }
  end

head = shown = nil
events.each do |l|
  head = l if l.start_with?('===')
  next if l.start_with?('#####') || !test.call(l)
  puts '', head unless shown == head
  shown = head
  puts "  #{l}" unless l == head
end
