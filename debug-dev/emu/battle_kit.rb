# Fights for tests: the game's own battle screen, from the first message to
# the last, played with real key presses.
#
#   require_relative 'harness'
#   require_relative 'battle_kit'
#
#   b = Fight.new(12)                       against troop 12, alone
#   b = Fight.new(12, party: [13, 17])      with these actors as companions
#   b = Fight.new(:three)                   any troop with at least 3 enemies
#   b = Fight.new(12) { |b| b.me.learn_skill(26) }    set things up first
#
#   b.press(:C)  b.press(:DOWN, :C)         keys: :C is Enter, :B is Esc
#   b.key(0x49)                             a letter key (Windows key code)
#   b.command(:attack)                      picks a command; also :skill, :item,
#                                           :guard, or a skill's name
#   b.pick("Heal")                          picks a line in the list that's open
#   b.aim(1)                                moves to the 2nd enemy or ally
#   b.me  b.actor  b.foes  b.friends        who's fighting, and whose turn it is
#   b.window(:enemy)                        a window, by what its variable starts with
#   b.text(:damagepreview)                  what it says, or nil if it's not on the screen
#   b.shown                                 the names of the windows on the screen
#   b.choose = 1                            the 2nd answer whenever there's a choice
#   b.over?                                 has the fight ended?
#
# Messages are closed as they come. A fight that gets stuck raises Fight::Stuck
# and says where.
require_relative 'real_keys'

class Fight
  class Stuck < StandardError; end
  LIMIT = 20_000      # frames for one key press; a long enemy turn takes a few hundred
  class << self; attr_accessor :now; end

  attr_reader :scene, :troop, :messages
  attr_accessor :choose

  def initialize(troop = :three, party: [], gold: 0)
    @troop = troop.is_a?(Integer) ? troop : $data_troops.compact.find { |t| t.members.size >= { :one => 1, :two => 2, :three => 3, :four => 4 }[troop] }.id
    party.each { |id| $game_party.add_actor(id) }
    $game_party.gain_gold(gold)
    @messages = []
    @frames = 0
    me.name = "Grimm" if me.name.empty?     # you type it yourself in the game
    yield self if block_given?
    Fight.now = self
    SceneManager.instance_variable_set(:@background_bitmap, Bitmap.new(640, 480))
    BattleManager.setup(@troop, true, true)
    BattleManager.save_bgm_and_bgs
    ev = Scene_Map.allocate
    SceneManager.instance_variable_set(:@scene, ev)
    SceneManager.instance_variable_set(:@stack, [])
    SceneManager.call(Scene_Battle)
    @scene = SceneManager.scene
    @scene.start
    @scene.post_start
    settle
  end

  def me;      $game_party.members[0];      end
  def actor;   BattleManager.actor;         end
  def foes;    $game_troop.alive_members;   end
  def friends; $game_party.alive_members;   end
  def over?;   !SceneManager.scene.equal?(@scene) || foes.empty? || friends.empty?; end

  def window(name)
    v = @scene.instance_variables.find { |n| n.to_s.start_with?("@#{name}") && @scene.instance_variable_get(n).is_a?(Window) }
    raise "This battle has no window @#{name}..." unless v
    @scene.instance_variable_get(v)
  end

  def seen?(w); !w.disposed? && w.visible && w.openness > 0 && (w.viewport.nil? || w.viewport.visible != false); end

  def text(name)
    w = window(name)
    seen?(w) ? words(w) : nil
  end

  def words(w); w.contents.ops.select { |o| o[0] == 'text' && !o[5].strip.empty? }.map { |o| o[5] }.join(' | '); end

  def shown
    @scene.instance_variables.select { |n| (w = @scene.instance_variable_get(n)).is_a?(Window) && seen?(w) }.map { |n| n.to_s.sub('@', '') }
  end

  # The window that keys go to.
  def active
    @scene.instance_variables.map { |n| @scene.instance_variable_get(n) }.find { |w| w.is_a?(Window_Selectable) && w.active && seen?(w) }
  end

  #--- Keys
  def press(*keys)
    keys.each do |k|
      break if over?
      hold([k])
      settle
    end
    self
  end

  def key(*codes)
    $KEYS_DOWN = codes
    hold([])
    $KEYS_DOWN = []
    settle
    self
  end

  # Until every window has finished opening or closing.
  def settle
    12.times { break if over?; hold([]) }
    self
  end

  def hold(keys)
    @frames = 0
    @mine = keys
    @scene.update
  ensure
    @mine = nil
    $HELD = []
  end

  # Called for every frame the engine draws, also while a turn plays out.
  # Presses Enter every few frames while there's a message.
  def frame
    @frames += 1
    raise Stuck, "nothing happens anymore at #{caller.grep(/Scene_|BattleManager|Window_|\.rb/).reject { |l| l.include?('battle_kit') }.first(6).join(' < ')}" if @frames > LIMIT
    if $game_message && $game_message.visible
      @messages.concat($game_message.texts - @messages.last(8))
      # A choice starts with nothing selected, so Down until it's on the
      # wanted line (choose, from 0).
      box  = $game_message.choice? && window(:message).instance_variable_get(:@choice_window)
      down = box && box.active && box.index != (choose || 0)
      $HELD = @frames % 4 != 0 ? [] : down ? [:DOWN] : [:C]
    else
      # Your key counts for one frame; whatever it starts goes on without it.
      $HELD = @mine || []
      @mine = nil
    end
  end

  #--- Playing
  # For a command with its own skill, give the skill's name.
  def command(what)
    w = window(:actor_command)
    raise "It's nobody's turn to choose" unless w.active
    list = w.instance_variable_get(:@list)
    at = list.index { |c| c[:symbol] == what } || list.index { |c| [c[:name]].flatten[0].to_s == what.to_s }
    raise "No command #{what.inspect} in #{list.map { |c| [[c[:name]].flatten[0], c[:symbol]] }.inspect}" unless at
    w.select(at)
    press(:C)
  end

  # A line in the open list of skills or items.
  def pick(name)
    w = active
    data = w.instance_variable_get(:@data) || []
    at = data.index { |i| i && i.name == name }
    raise "No #{name} in #{data.compact.map(&:name).inspect}" unless at
    w.select(at)
    press(:C)
  end

  # Puts the cursor on an enemy or ally, without choosing them yet.
  def aim(at)
    active.select(at)
    settle
  end

  # Plays on until it's this actor's turn (nil: anyone's), guarding for the
  # others. False if the fight ended first, or they died.
  def wait_for(who = nil)
    60.times do
      return false if over? || (who && who.dead?)
      return true if actor && window(:actor_command).active && window(:actor_command).open? && (who.nil? || actor == who)
      window(:actor_command).active && window(:actor_command).open? ? command(:guard) : settle
    end
    raise Stuck, "#{who ? who.name : 'nobody'} never got a turn"
  end

  # Marks every enemy and ally so nobody dies in a long test.
  def tough
    ($game_party.members + $game_troop.members).each { |b| b.define_singleton_method(:mhp) { 999_999 }; b.instance_variable_set(:@hp, 999_999) }
    self
  end
end

# The game prints notes for its makers during fights; they'd bury the results.
module Kernel
  alias battle_kit_p p
  def p(*a); Fight.now && caller(1, 1)[0] =~ /\A\d+:/ ? nil : battle_kit_p(*a); end
end

class << Graphics
  alias battle_kit_update update
  def update
    battle_kit_update
    Fight.now.frame if Fight.now && SceneManager.scene.equal?(Fight.now.scene)
  end
end
