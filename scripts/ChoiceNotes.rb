#==============================================================================
# ** Choice Notes                             BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    In a conversation, shows what the choice under the cursor does before
#    you pick it: Sins, souls and items, someone who joins you or is lost,
#    fights, and endings it locks you out of.
#
#  GOOD TO KNOW
#    - It's read from the game's own event, up to the next choice, and goes
#      by your save as it is now. For a fight it shows what happens when you
#      win.
#    - No note means nothing worth telling happens right away. What only
#      comes of it much later isn't always shown.
#    - Contains spoilers, of course. ENDINGS = false leaves out the ones
#      about endings. NO_SPOILERS = true only shows what it costs you,
#      Sins and fights: nothing about endings, who joins or leaves, or what
#      you get.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module ChoiceNotes
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED = true
  ENDINGS = true   # false = don't mention endings
  NO_SPOILERS = false   # true = only costs, Sins and fights

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  SIN, PRINCESSES, BOSSES = 38, 34, 11     # variables
  MAX_LINES = 6

  # name, switches: joined, died, locked up; needed for ending A?
  Companion = Struct.new(:name, :joined, :dead, :jailed, :for_a)
  COMPANIONS = [
    Companion.new("Dorothy",   111, 161, 189, true),  Companion.new("Victoria",  122, 162, 191, true),
    Companion.new("Elma",      118, 160, 190, true),  Companion.new("Goose",     152, 159, 192, true),
    Companion.new("Jeanne",    212, 211, 210, true),  Companion.new("Catherine", 214, 158, 194, true),
    Companion.new("Elisabeth", 156, 164, 193, true),  Companion.new("Miranda",   217, 219, 216, true),
    Companion.new("Red Hood",  408, 309, nil, false), Companion.new("Leaf",      16,  nil, nil, false),
  ]

  # Other switches that matter: [what to say, good/bad/none, ending it locks]
  SWITCHES = {
    124 => ["Goose is free", :good, nil],
    207 => ["Jeanne is revived", :good, nil],
    150 => ["Goose leaves for good", :bad, "A"],
    157 => ["Elisabeth won't join you", :bad, "A"],
    403 => ["Elisabeth leaves you later", :bad, "A"],
    166 => ["Nameless Trader is gone for good", :bad, nil],
    167 => ["Ezwald can't remove Sins anymore", :bad, nil],
    172 => ["The Prayer Master is gone for good", :bad, nil],
    206 => ["Keto is gone for good", :bad, nil],
    431 => ["Covenant with Rapunzel", :good, nil],
    432 => ["Covenant with Snow White", :good, nil],
    433 => ["Covenant with the Little Mermaid", :good, nil],
    434 => ["Covenant with Princess Frog", :good, nil],
    553 => ["Covenant with Cinderella", :good, nil],
    557 => ["Baphomet is gone for good", :bad, "D"],
    558 => ["The bonfire here starts ending D", :none, nil],
    183 => ["No way back until ending C is over", :bad, nil],
  }
  NEXT_CYCLE = 201   # common events
  DEATH      = 11
  REINFORCE  = 5     # Rops, who swaps one weapon for the next
  GOOSE_TENT = [118, 4]

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  class << self
    attr_accessor :notes    # { text of the choice => [[line, :good/:bad/:none]...] }
  end

  # Called when the choices are about to show.
  def self.read(interpreter, params)
    self.notes = {}
    read_choices(interpreter, params)
  rescue StandardError
    self.notes = {}      # better no note than no conversation
  end

  def self.read_choices(interpreter, params)
    return unless opt(:ENABLED)
    iv = lambda { |n| interpreter.instance_variable_get(n) }
    list, index, map, event = iv[:@list], iv[:@index], iv[:@map_id], iv[:@event_id]
    params[0].each_with_index do |text, i|
      next if defined?(NoHScenes) && NoHScenes.greyed?(text)   # it can't be picked
      at = branch(list, index, i)
      next unless at
      walk = Walk.new(map, event)
      walk.run(list, at + 1, list[at].indent)
      lines = walk.lines
      lines = opt(:NO_SPOILERS) ? [] : [["Goose stays with you", :good]] if forgiving_goose?(map, event, text)
      notes[text] = lines unless lines.empty?
    end
  end

  # Where the commands for choice i start.
  def self.branch(list, index, i)
    indent = list[index].indent
    (index + 1...list.size).each do |n|
      next unless list[n].indent == indent
      return n if list[n].code == 402 && list[n].parameters[0] == i
      return nil if list[n].code == 404
    end
    nil
  end

  # The Loyal Companions mod changes what this choice does.
  def self.forgiving_goose?(map, event, text)
    defined?(LoyalCompanions) && [map, event] == GOOSE_TENT && text == "Forgive her" && LoyalCompanions.opt(:ENABLED)
  end

  def self.deadlines?;     !(defined?(NoDeadlines) && NoDeadlines.opt(:ENABLED));    end
  def self.no_sin?;        defined?(NoSin) && NoSin.opt(:ENABLED);                   end
  def self.keep_level?;    defined?(KeepLevelling) && KeepLevelling.opt(:ENABLED);   end
  def self.number(n);      n.abs.to_s.reverse.scan(/\d{1,3}/).join(",").reverse;      end
  def self.signed(n);      (n < 0 ? "-" : "+") + number(n);                          end

  #==========================================================================
  # * Walk: goes through the commands without doing any of them, and notes
  #   what they would do.
  #==========================================================================
  class Walk
    SKIP_TO = { 111 => [411, 412], 301 => [601, 602, 603, 604] }

    def initialize(map, event)
      @map, @event = map, event
      @sw, @var, @self = {}, {}, {}
      @gold = @sin = @princess = 0
      @goods = Hash.new(0)
      @fight = @over = @cycle = false
      @steps = 0
    end

    def switch(id);   @sw.key?(id) ? @sw[id] : $game_switches[id];      end
    def variable(id); @var.key?(id) ? @var[id] : $game_variables[id];   end

    # Runs until the indent drops to base or an end. :stop = nothing after
    # this can be known, :exit = this list ends here.
    def run(list, i, base, depth = 0)
      while i < list.size
        c = list[i]
        return nil if base >= 0 && c.indent <= base
        @steps += 1
        return :stop if @steps > 4000 || @over
        r = command(list, i, c, depth)
        return r if r == :stop || r == :exit
        i = r.is_a?(Integer) ? r : i + 1
      end
      nil
    end

    # The next command on the same level with one of these codes.
    def ahead(list, i, codes)
      (i + 1...list.size).find { |n| list[n].indent == list[i].indent && codes.include?(list[n].code) } || list.size
    end

    def command(list, i, c, depth)
      p = c.parameters
      case c.code
      when 102 then return question(list, i, depth)
      when 103, 104 then return :stop
      when 101 then return nil
      when 111 then return true?(p, list, i) ? nil : ahead(list, i, [411, 412]) + 1
      when 411 then return ahead(list, i, [412])     # the other half of a branch that ran
      when 113 then return leave_loop(list, i)
      when 115 then return :exit
      when 117 then return common(p[0], depth)
      when 119 then return list.index { |x| x.code == 118 && x.parameters[0] == p[0] }
      when 121 then (p[0]..p[1]).each { |id| @sw[id] = p[2] == 0 }
      when 122 then set_variables(p)
      when 123 then @self[p[0]] = p[1] == 0
      when 125 then @gold += p[0] == 0 ? amount(p[1], p[2]) : -amount(p[1], p[2])
      when 126, 127, 128
        data = { 126 => $data_items, 127 => $data_weapons, 128 => $data_armors }[c.code]
        change_goods(c.code, data[p[0]], p[1] == 0 ? amount(p[2], p[3]) : -amount(p[2], p[3]))
      when 301 then @fight = true
      when 602, 603 then return ahead(list, i, [602, 603, 604])   # you got away, you lost
      when 353 then @over = true
      end
      nil
    end

    # Another question. If it comes to the same whatever you answer, the walk
    # goes on after it. If not, that's for the note of that question.
    def question(list, i, depth)
      done    = ahead(list, i, [404])
      answers = (i + 1...done).select { |n| [402, 403].include?(list[n].code) && list[n].indent == list[i].indent }
      walks = answers.map do |n|
        w = copy
        return :stop if w.run(list, n + 1, list[n].indent, depth)
        w
      end
      return :stop if walks.empty? || walks.map { |w| w.everything }.uniq.size > 1
      walks[0].instance_variables.each { |v| instance_variable_set(v, walks[0].instance_variable_get(v)) }
      done + 1
    end

    def copy
      w = dup
      [:@sw, :@var, :@self, :@goods].each { |v| w.instance_variable_set(v, instance_variable_get(v).dup) }
      w
    end

    def leave_loop(list, i)
      at = (i + 1...list.size).find { |n| list[n].code == 413 && list[n].indent < list[i].indent }
      at ? at + 1 : list.size
    end

    def common(id, depth)
      return @over = true  if id == DEATH
      return (@cycle = true) && :stop if id == NEXT_CYCLE
      return :stop if id == REINFORCE
      return nil if depth > 6 || (defined?(NoHScenes) && NoHScenes.skip?(id))
      ce = $data_common_events[id]
      ce && run(ce.list, 0, -1, depth + 1) == :stop ? :stop : nil
    end

    def amount(type, n); type == 0 ? n : variable(n); end

    # Is this condition true now? Switches and variables the walk has
    # changed count; for the rest the game itself answers.
    def true?(p, list, i)
      case p[0]
      when 0 then return switch(p[1]) == (p[2] == 0)
      when 1 then return compare(variable(p[1]), p[2] == 0 ? p[3] : variable(p[3]), p[4])
      when 2 then return @self[p[1]] == (p[2] == 0) if @self.key?(p[1])
      when 7
        gold = $game_party.gold + @gold
        return p[2] == 0 ? gold >= p[1] : p[2] == 1 ? gold <= p[1] : gold < p[1]
      when 12 then return false      # a script: don't run it just to look
      end
      ask = Game_Interpreter.new
      { :@map_id => @map, :@event_id => @event, :@list => [list[i], list[-1]], :@index => 0,
        :@indent => list[i].indent, :@params => p }.each { |n, v| ask.instance_variable_set(n, v) }
      ask.command_111
      ask.instance_variable_get(:@branch)[list[i].indent] ? true : false
    end

    def compare(a, b, how)
      case how
      when 0 then a == b
      when 1 then a >= b
      when 2 then a <= b
      when 3 then a > b
      when 4 then a < b
      else a != b
      end
    end

    def set_variables(p)
      return (p[0]..p[1]).each { |id| @var[id] = other_value(p) } if p[2] == 0
      return unless p[3] == 0 || p[3] == 1
      n = amount(p[3], p[4])
      (p[0]..p[1]).each do |id|
        old = variable(id)
        now = p[2] == 1 ? old + n : p[2] == 2 ? old - n : old
        @sin      += now - old if id == SIN && !(now > old && ChoiceNotes.no_sin?)
        @princess += now - old if id == PRINCESSES
        @var[id] = now
      end
    end

    def other_value(p)
      return amount(p[3], p[4]) if p[3] < 2
      p[3] == 3 && p[4] == 7 && p[5] == 2 ? $game_party.gold + @gold : 0
    end

    def change_goods(code, item, n)
      return if item.nil?
      return if n < 0 && !$game_party.has_item?(item, true) && @goods[item] <= 0
      return if n < 0 && defined?(SkeletonKey) && code == 126 && item.id == SkeletonKey::KEY && SkeletonKey.on?
      n = -$game_party.item_number(item) if n < 0 && -n > $game_party.item_number(item)
      @goods[item] += n
    end

    #------------------------------------------------------------------------
    # * What there is to say, the worst first
    #------------------------------------------------------------------------
    def lines
      ChoiceNotes.opt(:NO_SPOILERS) ? costs : everything
    end

    # Without spoilers: only what it costs you, Sins, and fights.
    def costs
      l = []
      l << [sins, @sin > 0 ? :bad : :good] if @sin != 0
      l << ["Starts a fight", :none] if @fight
      l << ["#{ChoiceNotes.signed(@gold)} souls", :none] if @gold < 0
      shorten(l + goods_lines.select { |text, _| text[0, 1] == "-" })
    end

    def sins; "#{'+' if @sin > 0}#{@sin} #{@sin.abs == 1 ? 'Sin' : 'Sins'}"; end

    def everything
      return [["Game over", :bad]] if @over
      return [["Starts the next cycle", :none]] if @cycle
      bad, good, plain = [], [], []
      locks = []
      people(bad, good, locks)
      SWITCHES.each do |id, (text, kind, ending)|
        next unless @sw[id] && !$game_switches[id]
        { :bad => bad, :good => good, :none => plain }[kind] << [text, kind]
        locks << ending if ending
      end
      bad << ["No more levelling up", :bad] if @sw[172] && !$game_switches[172] && !ChoiceNotes.keep_level?
      too_late(bad, locks)
      bad.concat(locks.uniq.sort.map { |e| ["Locks ending #{e}", :bad] }) if ChoiceNotes.opt(:ENDINGS)
      bad  << [sins, :bad]  if @sin > 0
      good << [sins, :good] if @sin < 0
      plain.unshift(["Starts a fight", :none]) if @fight
      good << ["#{ChoiceNotes.signed(@gold)} souls", :good] if @gold > 0
      bad  << ["#{ChoiceNotes.signed(@gold)} souls", :none] if @gold < 0
      shorten(bad + plain + good + goods_lines)
    end

    def people(bad, good, locks)
      COMPANIONS.each do |c|
        if c.dead && @sw[c.dead] && !$game_switches[c.dead]
          bad << ["#{c.name} is lost for good", :bad]
        elsif c.jailed && @sw[c.jailed] && !$game_switches[c.jailed]
          bad << ["#{c.name} is locked up for good", :bad]
        elsif @sw[c.joined] && !$game_switches[c.joined]
          good << ["#{c.name} joins you", :good]
          next
        else
          next
        end
        locks << "A" if c.for_a
      end
    end

    # The 4th princess, and who can't be recruited after her.
    def too_late(bad, locks)
      return unless @princess > 0 && $game_variables[PRINCESSES] < 4 && $game_variables[PRINCESSES] + @princess >= 4
      return unless ChoiceNotes.deadlines?
      late = [["Elma", 118, [160, 190, 119, 115, 116]], ["Jeanne", 207, [206, 211]], ["Catherine", 214, [158, 194, 182]]]
      late = late.reject { |_, done, gone| $game_switches[done] || gone.any? { |s| $game_switches[s] } }
      return if late.empty?
      bad << ["Too late for #{late.map { |n, _, _| n }.join(', ')}", :bad]
      locks << "A"
    end

    def goods_lines
      @goods.reject { |_, n| n == 0 }.sort_by { |_, n| n < 0 ? 0 : 1 }.map do |item, n|
        ["#{n < 0 ? '-' : '+'} #{item.name}#{n.abs > 1 ? " x#{n.abs}" : ''}", n < 0 ? :none : :good]
      end
    end

    def shorten(all)
      return all if all.size <= MAX_LINES
      all[0, MAX_LINES - 1] + [["and #{all.size - MAX_LINES + 1} more", :none]]
    end
  end
end

class Game_Interpreter
  #--------------------------------------------------------------------------
  # * Show Choices: look ahead before they come up
  #--------------------------------------------------------------------------
  alias choicenotes_setup_choices setup_choices
  def setup_choices(params)
    choicenotes_setup_choices(params)
    ChoiceNotes.read(self, params)
  end
end

#==============================================================================
# ** The note, next to the choices
#==============================================================================
class Window_ChoiceNote < Window_Base
  LINE   = 22
  SIZE   = 20
  COLORS = { :good => Color.new(130, 230, 130), :bad => Color.new(255, 150, 130), :none => Color.new(255, 255, 255) }

  attr_reader :lines

  def initialize(lines)
    @lines = lines
    super(0, 0, 200, LINE * lines.size + standard_padding * 2)
    contents.font.size = SIZE
    self.width = [lines.map { |t, _| text_size(t).width }.max + 12 + standard_padding * 2, Graphics.width].min
    create_contents
    contents.font.size = SIZE
    lines.each_with_index do |(text, kind), i|
      change_color(COLORS[kind])
      draw_text(4, i * LINE, contents.width - 8, LINE, text)
    end
  end

  # Above the choices, or below them when they're at the top. Beside them if
  # there's no room there.
  def place(list, message, title)
    extra  = title ? title.height : 0
    self.x = Graphics.width - width
    self.y = list.y < message.y ? list.y - extra - height : list.y + list.height + extra
    if y < 0 || y + height > Graphics.height
      self.x = [list.x - width, 0].max
      self.y = [[list.y, Graphics.height - height].min, 0].max
    end
    self.z = list.z + 1
  end
end

class Window_ChoiceList
  alias choicenotes_update update
  def update
    choicenotes_update
    choicenotes_show
  end

  def choicenotes_show
    lines = choicenotes_lines
    return choicenotes_close unless lines
    title = @killconfirm_title && !@killconfirm_title.disposed? ? @killconfirm_title : nil
    return if @choicenotes_window && @choicenotes_window.lines.equal?(lines) && @choicenotes_title.equal?(title)
    choicenotes_close
    @choicenotes_title  = title
    @choicenotes_window = Window_ChoiceNote.new(lines)
    @choicenotes_window.place(self, @message_window, title)
  end

  # Those of the choice under the cursor. While the Kill Confirm mod asks if
  # you're sure, those of the choice it asks about.
  def choicenotes_lines
    return nil unless active && open? && ChoiceNotes.notes && !ChoiceNotes.notes.empty?
    choices, at = @killconfirm ? @killconfirm : [$game_message.choices, index]
    at && at >= 0 ? ChoiceNotes.notes[choices[at]] : nil
  end

  def choicenotes_close
    @choicenotes_window.dispose if @choicenotes_window && !@choicenotes_window.disposed?
    @choicenotes_window = nil
  end

  alias choicenotes_dispose dispose
  def dispose
    choicenotes_close
    choicenotes_dispose
  end
end
