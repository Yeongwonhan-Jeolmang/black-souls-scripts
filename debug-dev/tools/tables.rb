# For the generators: compares a generated table with the one in a mod, or
# puts it there when the tool is run with --write.
module Tables
  WRITE = !ARGV.delete('--write').nil?

  # name = "EVENTS", text = "  EVENTS = {\n ... \n  }\n"
  def self.put(mod, name, text)
    file = Cfg.mod(mod)
    src  = File.read(file, encoding: 'UTF-8')
    old  = src[/^  #{name} = (?:[\[{]\n.*?^  [\]}]\n|.*?\n)/m] or raise "#{mod}.rb has no table #{name}"
    if old == text
      puts "#{mod} #{name}: the same"
    elsif WRITE
      File.binwrite(file, src.sub(old) { text })
      puts "#{mod} #{name}: written"
    else
      puts "#{mod} #{name}: DIFFERENT (run with --write to put the new one in the script)"
    end
  end
end
