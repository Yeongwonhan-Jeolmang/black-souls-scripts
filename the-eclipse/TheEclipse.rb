#==============================================================================
# ** The Eclipse                              BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Turns the whole game into a dark-fantasy nightmare in the spirit of
#    Berserk. The sun has been eaten. You carry a Mark that draws the dead to
#    you, a big piece of iron, and a rage that isn't entirely yours.
#
#    HOW IT PLAYS
#    The sun       Goes dark as you win fights (a step every 2 wins, 5 steps).
#                  Each step makes enemies stronger and the world darker, but
#                  they carry more souls. A bonfire brings it back.
#    The Feast     While the sun is gone, the dead come for the Mark: attacks
#                  out of nowhere wherever there are enemies.
#    Rage          Fills as you hit and get hit. Full, it's a command in
#                  battle: twice the attack and speed, and every swing hits
#                  all of them. But you can't steer it, it burns your HP,
#                  you hardly heal, and it leaves you slow. Close to death
#                  it takes over by itself.
#    The Offering  When you fall and a companion still stands, you can offer
#                  them to get back up. The Mark deepens each time.
#    Enemies       More HP, attack, defense and speed (bosses a bit less).
#    Eclipsed      Some normal enemies are dark red, much tougher, and worth
#                  twice the souls.
#    Bosses        At half HP they shed their shape: bigger, stronger, rid of
#                  what you put on them, and about to act.
#    The Mark      Enemies go for you before your companions. On the map it
#                  glows when one is near.
#    No waiting    Enemies' gauges keep filling, slowly, while you choose.
#    Healing       Weaker, and weaker again with every healing item in the
#                  same fight. A bonfire fills only half of your flasks.
#    Ailments      Hit you more often, and most of them last longer.
#    The hunt      Enemies notice you from further away and run faster.
#    Hollowing     Each death takes 6% of your max HP, up to 30%. Picking up
#                  your lost souls or beating a boss gives it all back.
#    Souls         Fewer from enemies, higher prices, and running from a
#                  fight costs you a tenth of what you carry.
#
#    HOW IT LOOKS AND SOUNDS
#    Colors drain toward ink and blood as the sun goes, ash falls, a black sun
#    hangs over every fight, critical hits slash across the screen, blood
#    closes in when you're nearly dead, windows and title screen are changed,
#    and the music sinks.
#
#    WHAT IT SAYS
#    People talk about the Eclipse: rewritten lines, and new ones when you
#    talk to them again, which change as the sun goes. Bosses speak when they
#    change, there are dreams at bonfires, and battle texts and some item
#    descriptions are new. The texts are at the bottom of this script.
#
#    Works on any save, and nothing it does is permanent: switch it off or
#    remove it and the game is as it was. The story goes its usual way.
#
#  INSTALL
#    Easiest: use the Scripts.rvdata2 that comes with it (see the README).
#    Or insert a new slot directly ABOVE "Main" (the very last script) and
#    paste this in. It needs no other script, and it's on from the start.
#
#==============================================================================

module TheEclipse
  #============================================================================
  # SETTINGS
  #============================================================================

  ENABLED    = true     # false = this script does nothing

  # How hard: :partial (hard), :total (much harder: count on
  # having to be about twice as strong) or :black_sun (cruel)
  LEVEL      = :total

  # Each part can be switched off by itself.
  SUN        = true     # winning fights makes the next ones harder until you rest
  FEAST      = true     # while the sun is gone, the dead attack you as you walk
  RAGE       = true     # the Rage command in battle
  OFFERING   = true     # offer a companion to get back up
  MARK       = true     # enemies go for you first; it glows when they're near
  ECLIPSED   = true     # some enemies are Eclipsed
  BOSSES     = true     # bosses get stronger at half HP
  NO_WAITING = true     # enemies' gauges fill while you choose
  HEALING    = true     # weaker healing, fewer flasks
  AILMENTS   = true     # ailments hit more often and last longer
  DARKNESS   = true     # the dark around you on the map
  HUNT       = true     # enemies notice you from further away and are faster
  HOLLOWING  = true     # dying takes max HP
  SOULS      = true     # fewer souls, higher prices, running costs souls
  WORDS      = true     # the new dialogue, dreams and texts
  LOOK       = true     # colors, ash, the black sun in fights, windows, title
  BLOOD      = true     # slashes, spatter, and red edges when you're nearly dead
  MUSIC      = true     # lower music
  SAVE_AT_BONFIRES = false  # true = you can only save next to a bonfire

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  LEVELS = {
    #              enemies: HP, attack (bosses' own), defense, speed; then healing, flasks, gauge while choosing, souls, prices
    :partial   => { :hp => 1.3, :boss_hp => 1.15, :atk => 1.15, :boss_atk => 1.05, :def => 1.0, :agi => 1.1,
                    :heal => 0.9, :flasks => 0.75, :clock => 0.04, :souls => 0.85, :price => 1.25, :eclipsed => 10 },
    :total     => { :hp => 1.6, :boss_hp => 1.35, :atk => 1.3, :boss_atk => 1.15, :def => 1.1, :agi => 1.2,
                    :heal => 0.75, :flasks => 0.5,  :clock => 0.12, :souls => 0.7,  :price => 1.5,  :eclipsed => 17 },
    :black_sun => { :hp => 2.2, :boss_hp => 1.7, :atk => 1.5, :boss_atk => 1.3, :def => 1.2, :agi => 1.35,
                    :heal => 0.6,  :flasks => 0.34, :clock => 0.22, :souls => 0.5,  :price => 2.0,  :eclipsed => 25 },
  }

  STEPS         = 5      # of the sun
  WINS_PER_STEP = 2
  STEP_POWER    = 0.05   # HP and attack for each step
  STEP_SOULS    = 0.10

  ECLIPSED_HP   = 1.6
  ECLIPSED_ATK  = 1.25
  DAWN          = 1.25   # a boss's attack, magic and speed after half HP

  HEAL_TIRED    = 0.85   # each healing item in the same fight ...
  HEAL_LEAST    = 0.4    # ... down to this

  HOLLOW_STEP   = 0.06
  HOLLOW_MOST   = 5      # deaths that count

  AILMENT_RATE  = 1.25
  AILMENT_TURNS = 1.5
  RUN_COST      = 10     # percent of your souls

  # Poison, blind, silence, confusion, sleep, paralysis, stun, bleed, stomach
  # acid, burning, frozen, no hands, brittle, frail, fear, slow.
  BAD    = [2, 3, 4, 5, 6, 7, 8, 26, 28, 29, 31, 37, 54, 55, 56, 63]
  # The ones that take your turn away or stop all healing don't last longer:
  # you'd have no way out.
  LONGER = BAD - [5, 6, 7, 8, 31, 55]

  FEAST_STEPS = 45       # about this many steps between attacks
  RAGE_STATE  = 35       # the game's own: twice attack and speed, out of control
  RAGE_SKILL  = 171      # Berserker's Roar, which gives it
  RAGE_TURNS  = 5
  RAGE_BURN   = 5        # percent of max HP for each of your turns in it
  RAGE_HIT    = 4        # what fills it: a hit, a kill, and all your HP lost once
  RAGE_KILL   = 10
  RAGE_HURT   = 80

  FLASKS    = [1, 2]          # Herb Flask, Herb Flask M
  BONFIRES  = [1, 185, 189]   # common events
  DEATHS    = [11, 186, 188]
  RETRIEVAL = 32

  def self.opt(name)
    const_get(name)
  end

  def self.on?(part = nil)
    opt(:ENABLED) && (part.nil? || opt(part))
  end

  def self.level(what)
    (LEVELS[opt(:LEVEL)] || LEVELS[:total])[what]
  end

  #--------------------------------------------------------------------------
  # * What is kept in your save: fights won since you rested, and deaths
  #--------------------------------------------------------------------------
  def self.kept(name); $game_system.instance_variable_get(name).to_i; end
  def self.keep(name, n); $game_system.instance_variable_set(name, n); end

  def self.wins;   kept(:@eclipse_wins);   end
  def self.deaths; kept(:@eclipse_deaths); end

  def self.rage; kept(:@eclipse_rage); end
  def self.rage=(n); keep(:@eclipse_rage, [[n.to_i, 0].max, 100].min); end

  def self.hero; $game_party && $game_party.members[0]; end

  # 0 = full sun, 5 = gone.
  def self.step
    on?(:SUN) ? [wins / WINS_PER_STEP, STEPS].min : 0
  end

  def self.won(boss)
    before = step
    keep(:@eclipse_wins, [wins + 1, STEPS * WINS_PER_STEP].min)
    lines = []
    lines << (step == STEPS ? "The sun is gone" : "The sun is fading: #{step} of #{STEPS}") if step > before
    lines << "Your strength returns" if boss && restore
    EclipseBanner.show(lines.join(".  ")) unless lines.empty?
  end

  def self.rested
    before = step
    keep(:@eclipse_wins, 0)
    self.rage = 0
    keep(:@eclipse_talk_round, kept(:@eclipse_talk_round) + 1)
    EclipseBanner.show("The sun returns") if before > 0
  end

  def self.died
    return unless on?(:HOLLOWING)
    keep(:@eclipse_deaths, [deaths + 1, HOLLOW_MOST].min)
    EclipseBanner.show("You are hollowing: max HP -#{(deaths * HOLLOW_STEP * 100).round}%")
  end

  # Gives back the max HP that dying took. False if there was nothing to.
  def self.restore
    return false if deaths == 0
    shown = on?(:HOLLOWING)
    keep(:@eclipse_deaths, 0)
    shown
  end

  def self.max_hp_rate
    on?(:HOLLOWING) ? 1.0 - HOLLOW_STEP * deaths : 1.0
  end

  #--------------------------------------------------------------------------
  # * Enemies
  #--------------------------------------------------------------------------
  def self.boss?(enemy)
    enemy.collapse_type == 1 || enemy.state_rate(1) <= 0
  end

  def self.enemy_rate(param, enemy)
    sun = 1.0 + STEP_POWER * step
    case param
    when 0    then level(boss?(enemy) ? :boss_hp : :hp) * sun * (enemy.eclipsed? ? ECLIPSED_HP : 1)
    when 2, 4 then level(boss?(enemy) ? :boss_atk : :atk) * sun * (enemy.eclipsed? ? ECLIPSED_ATK : 1) * (enemy.eclipse_dawn? ? DAWN : 1)
    when 3, 5 then level(:def)
    when 6    then level(:agi) * (enemy.eclipse_dawn? ? DAWN : 1)
    else 1.0
    end
  end

  def self.soul_rate(enemy)
    (on?(:SOULS) ? level(:souls) : 1.0) * (1.0 + STEP_SOULS * step) * (enemy.eclipsed? ? 2 : 1)
  end

  #--------------------------------------------------------------------------
  # * Healing, flasks, prices
  #--------------------------------------------------------------------------
  def self.heal_rate(times)
    level(:heal) * [HEAL_TIRED ** times, HEAL_LEAST].max
  end

  def self.flasks(full)
    (full * level(:flasks)).ceil
  end

  def self.price(n)
    on?(:SOULS) ? (n * level(:price)).ceil : n
  end

  # An item someone gets HP back from.
  def self.healing_item?(item)
    item.is_a?(RPG::Item) && ((item.damage.recover? && item.damage.to_hp?) || item.effects.any? { |e| e.code == 11 })
  end

  #--------------------------------------------------------------------------
  # * Is there a bonfire within 3 steps?
  #--------------------------------------------------------------------------
  def self.by_bonfire?
    $game_map.events.values.any? do |e|
      list = e.list
      list && list.any? { |c| c.code == 117 && BONFIRES.include?(c.parameters[0]) } &&
        e.distance_x_from($game_player.x).abs <= 3 && e.distance_y_from($game_player.y).abs <= 3
    end
  end
end

#==============================================================================
# ** Enemies: stats, souls, Eclipsed ones, bosses at half HP
#==============================================================================
class Game_Enemy < Game_Battler
  def eclipsed?;     !!@eclipse_eclipsed; end
  def eclipse_dawn?; !!@eclipse_dawn;     end

  # The game's own multiplier for later cycles; every stat goes through it.
  alias eclipse_dif_rate dif_rate
  def dif_rate(param_id)
    rate = eclipse_dif_rate(param_id)
    TheEclipse.on? ? rate * TheEclipse.enemy_rate(param_id, self) : rate
  end

  alias eclipse_gold gold
  def gold
    n = eclipse_gold
    TheEclipse.on? ? (n * TheEclipse.soul_rate(self)).round : n
  end

  def eclipse_become_eclipsed
    @eclipse_eclipsed = true
    @original_name = "Eclipsed #{@original_name}"
    @hp = mhp
  end

  # A boss at half HP.
  def eclipse_start_dawn
    @eclipse_dawn = true
    TheEclipse::BAD.each { |id| remove_state(id) }
    8.times { |i| remove_buff(i) if debuff?(i) }
    @ap = [@ap.to_i, ATB::MAX_AP * 9 / 10].max unless chanting?
  end

  def eclipse_dawn_now?
    !@eclipse_dawn && alive? && !hidden? && hp > 1 && hp * 2 <= mhp && TheEclipse.boss?(self)
  end
end

class Game_Troop < Game_Unit
  alias eclipse_setup setup
  def setup(*args)
    eclipse_setup(*args)
    return unless TheEclipse.on?(:ECLIPSED)
    chosen = @enemies.select { |e| !TheEclipse.boss?(e) && rand(100) < TheEclipse.level(:eclipsed) }
    return if chosen.empty?
    # The letters (Hollow A, B) go by the names, so they're given out again.
    @enemies.each { |e| e.letter = ""; e.plural = false }
    @names_count = {}
    chosen.each { |e| e.eclipse_become_eclipsed }
    make_unique_names
  end
end

#==============================================================================
# ** Rage, blood, and who gets hit
#==============================================================================
class Game_Battler < Game_BattlerBase
  alias eclipse_execute_damage execute_damage
  def execute_damage(user)
    before = hp
    eclipse_execute_damage(user)
    lost = before - hp
    return if lost <= 0 || !$game_party.in_battle
    hero = TheEclipse.hero
    if TheEclipse.on?(:RAGE) && !(hero && hero.eclipse_raging?)
      if equal?(hero)
        TheEclipse.rage += [TheEclipse::RAGE_HURT * lost / mhp, 1].max
      elsif enemy? && user.equal?(hero)
        TheEclipse.rage += TheEclipse::RAGE_HIT + (hp <= 0 ? TheEclipse::RAGE_KILL : 0)
      end
    end
    if TheEclipse.on?(:BLOOD)
      EclipseInk.slash if enemy? && user && user.actor? && (@result.critical || (user.equal?(hero) && hero.eclipse_raging?))
      EclipseInk.spatter if lost * 4 >= mhp
    end
  end
end

class Game_Action
  # In a rage every swing hits all of them.
  alias eclipse_make_targets make_targets
  def make_targets
    if subject.actor? && subject.eclipse_raging? && item && item.id == subject.attack_skill_id && item.is_a?(RPG::Skill)
      return $game_troop.alive_members
    end
    eclipse_make_targets
  end
end

class Sprite_Battler < Sprite_Base
  alias eclipse_update update
  def update
    eclipse_update
    red = !!(@battler && @battler.enemy? && @battler.eclipsed?)
    return if red == @eclipse_red || (@eclipse_red.nil? && !red)
    @eclipse_red = red
    self.tone = red ? Tone.new(70, -80, -70, 60) : Tone.new(0, 0, 0, 0)
  end

  # A boss that sheds its shape grows.
  alias eclipse_grow_update update
  def update
    eclipse_grow_update
    return unless @battler && @battler.enemy? && @battler.eclipse_dawn? && @eclipse_grown.to_i < 40
    @eclipse_size ||= zoom_x
    @eclipse_grown = @eclipse_grown.to_i + 1
    self.zoom_x = self.zoom_y = @eclipse_size * (1 + 0.25 * @eclipse_grown / 40)
  end
end

#==============================================================================
# ** You: healing, ailments, max HP
#==============================================================================
class Game_Actor < Game_Battler
  attr_accessor :eclipse_heals

  alias eclipse_param_rate param_rate
  def param_rate(param_id)
    rate = eclipse_param_rate(param_id)
    param_id == 0 && TheEclipse.on? ? rate * TheEclipse.max_hp_rate : rate
  end

  # 2 = how much healing does for you
  # (and 0 = how likely enemies are to pick you)
  alias eclipse_sparam sparam
  def sparam(sparam_id)
    rate = eclipse_sparam(sparam_id)
    if sparam_id == 0
      rate *= 2 if equal?(TheEclipse.hero) && TheEclipse.on?(:MARK)
    elsif sparam_id == 2
      rate *= TheEclipse.heal_rate($game_party.in_battle ? @eclipse_heals.to_i : 0) if TheEclipse.on?(:HEALING)
      rate *= 0.25 if eclipse_raging?
    end
    rate
  end

  #--------------------------------------------------------------------------
  # * Rage: the game's own status, with a price
  #--------------------------------------------------------------------------
  attr_accessor :eclipse_rage, :eclipse_offered

  def eclipse_raging?
    !!@eclipse_rage && state?(TheEclipse::RAGE_STATE)
  end

  # The status of a rage that starts by itself.
  def eclipse_take_over
    @eclipse_rage = true
    add_state(TheEclipse::RAGE_STATE)
  end

  alias eclipse_remove_state remove_state
  def remove_state(state_id)
    return if state_id == 1 && @eclipse_offered == true && $game_party.in_battle   # offered: gone for this fight
    over = state_id == TheEclipse::RAGE_STATE && eclipse_raging?
    eclipse_remove_state(state_id)
    return unless over
    @eclipse_rage = false
    TheEclipse.rage = 0
    add_debuff(6, 3) if $game_party.in_battle && alive?
  end

  alias eclipse_state_rate state_rate
  def state_rate(state_id)
    rate = eclipse_state_rate(state_id)
    TheEclipse::BAD.include?(state_id) && TheEclipse.on?(:AILMENTS) ? rate * TheEclipse::AILMENT_RATE : rate
  end

  alias eclipse_reset_state_counts reset_state_counts
  def reset_state_counts(state_id)
    eclipse_reset_state_counts(state_id)
    @state_turns[state_id] = TheEclipse::RAGE_TURNS if state_id == TheEclipse::RAGE_STATE && @eclipse_rage
    return unless TheEclipse::LONGER.include?(state_id) && TheEclipse.on?(:AILMENTS)
    turns = @state_turns[state_id].to_i
    @state_turns[state_id] = (turns * TheEclipse::AILMENT_TURNS).ceil if turns > 0
  end

  alias eclipse_item_apply item_apply
  def item_apply(user, item)
    eclipse_item_apply(user, item)
    @eclipse_heals = @eclipse_heals.to_i + 1 if $game_party.in_battle && @result.hit? && TheEclipse.healing_item?(item)
  end
end

#==============================================================================
# ** Fights: wins, running, the start
#==============================================================================
class << BattleManager
  alias eclipse_battle_start battle_start
  def battle_start
    $game_party.members.each { |m| m.eclipse_heals = 0; m.eclipse_offered = m.eclipse_rage = nil }
    EclipseInk.clear
    eclipse_battle_start
  end

  alias eclipse_battle_end battle_end
  def battle_end(result)
    boss = result == 0 && $game_troop.members.any? { |e| TheEclipse.boss?(e) }
    TheEclipse.rage = 0 if TheEclipse.hero && TheEclipse.hero.eclipse_raging?
    $game_party.members.each { |m| m.eclipse_offered = m.eclipse_rage = nil }
    eclipse_battle_end(result)
    TheEclipse.won(boss) if result == 0 && TheEclipse.on?
  end

  alias eclipse_process_escape process_escape
  def process_escape
    got_away = eclipse_process_escape
    if got_away && TheEclipse.on?(:SOULS)
      lost = $game_party.gold * TheEclipse::RUN_COST / 100
      $game_party.lose_gold(lost)
      EclipseBanner.show("You dropped #{lost} souls as you ran") if lost > 0
    end
    got_away
  end
end

class Scene_Battle < Scene_Base
  #--------------------------------------------------------------------------
  # * Enemies' gauges fill while you choose. They stop just short of full,
  #   so nobody interrupts you; a full one acts as soon as you've chosen.
  #--------------------------------------------------------------------------
  alias eclipse_update_basic update_basic
  def update_basic
    eclipse_update_basic
    return unless BattleManager.actor && TheEclipse.on?(:NO_WAITING) && eclipse_choosing?
    @eclipse_frame = @eclipse_frame.to_i + 1
    return unless @eclipse_frame % ATB::REFRESH_FRAME == 0
    $game_troop.alive_members.each { |e| e.eclipse_fill_gauge(TheEclipse.level(:clock)) }
  end

  def eclipse_choosing?
    [@actor_command_window, @skill_window, @item_window, @actor_window, @enemy_window].any? do |w|
      w && !w.disposed? && w.active
    end
  end

  # After everything anyone does: has a boss just reached half HP?
  alias eclipse_process_action_end process_action_end
  def process_action_end
    who = @subject
    eclipse_process_action_end
    return if scene_changing? || !TheEclipse.on? || !$game_party.in_battle
    eclipse_rage_burns(who)
    $game_troop.alive_members.each { |e| eclipse_dawn(e) if e.eclipse_dawn_now? } if TheEclipse.on?(:BOSSES)
    eclipse_offer
    eclipse_rage_wakes
  end

  def eclipse_say(text, face = nil)
    @log_window.clear
    $game_message.background = 1 unless face
    $game_message.position = 1 unless face
    [text].flatten.each { |l| $game_message.add(l) }
    wait_for_message
  end

  #--------------------------------------------------------------------------
  # * Rage
  #--------------------------------------------------------------------------
  alias eclipse_create_actor_command_window create_actor_command_window
  def create_actor_command_window
    eclipse_create_actor_command_window
    @actor_command_window.set_handler(:eclipse_rage, method(:eclipse_command_rage))
  end

  def eclipse_command_rage
    BattleManager.actor.eclipse_rage = true
    BattleManager.actor.input.set_skill(TheEclipse::RAGE_SKILL)
    next_command
  end

  def eclipse_rage_burns(who)
    return unless who && who.actor? && who.alive? && who.eclipse_raging?
    who.hp = [who.hp - who.mhp * TheEclipse::RAGE_BURN / 100, 1].max
    refresh_status
  end

  # Full, and you're nearly dead: it doesn't ask.
  def eclipse_rage_wakes
    me = TheEclipse.hero
    return unless TheEclipse.on?(:RAGE) && TheEclipse.rage >= 100 && $game_troop.alive_members.any?
    return unless me && me.alive? && me.movable? && !me.eclipse_raging? && me.hp * 4 <= me.mhp
    me.eclipse_take_over
    $game_troop.screen.start_flash(Color.new(160, 0, 0, 220), 40)
    Audio.se_play("Audio/SE/Monster4", 90, 70) rescue nil
    refresh_status
    @log_window.clear
    @log_window.add_text("The beast in #{me.name} slips its chain!")
    2.times { @log_window.wait }
    @log_window.clear
  end

  #--------------------------------------------------------------------------
  # * The Offering: a companion for you, once a fight
  #--------------------------------------------------------------------------
  def eclipse_offer
    me = TheEclipse.hero
    return unless TheEclipse.on?(:OFFERING) && me && me.dead? && !me.eclipse_offered && $game_troop.alive_members.any?
    others = $game_party.alive_members
    return if others.empty?
    me.eclipse_offered = :asked
    picked = 0
    $game_message.add("The Mark whispers: one of them, for you.")
    $game_message.choices.push("Stay down")
    others.first(3).each { |m| $game_message.choices.push("Offer #{m.name}") }
    $game_message.choice_cancel_type = 1
    $game_message.choice_proc = Proc.new { |n| picked = n }
    @log_window.clear
    wait_for_message
    me.eclipse_offered = nil
    if picked == 0
      me.eclipse_offered = :asked     # asked only once
      return
    end
    gift = others[picked - 1]
    gift.add_state(1)
    gift.eclipse_offered = true
    gift.perform_collapse_effect
    me.remove_state(1)
    me.hp = me.mhp / 2
    me.eclipse_offered = :risen
    TheEclipse.keep(:@eclipse_deaths, [TheEclipse.deaths + 1, TheEclipse::HOLLOW_MOST].min)
    $game_troop.screen.start_flash(Color.new(0, 0, 0, 255), 60)
    Audio.se_play("Audio/SE/Darkness3", 90, 60) rescue nil
    refresh_status
    eclipse_say(["#{gift.name} doesn't scream.", "You get up."])
  end

  def eclipse_dawn(enemy)
    enemy.eclipse_start_dawn
    $game_troop.screen.start_flash(Color.new(120, 0, 0, 200), 40)
    Audio.se_play("Audio/SE/Darkness3", 80, 70) rescue nil
    if TheEclipse.on?(:WORDS)
      eclipse_say(EclipseWords.boss_line(enemy.enemy.name))
    end
    @log_window.clear
    @log_window.add_text("#{enemy.name} sheds its shape!")
    2.times { @log_window.wait }
    @log_window.clear
  end
end

class Game_Battler < Game_BattlerBase
  def eclipse_fill_gauge(rate)
    more = ap_gain_point * ATB::REFRESH_FRAME * rate
    if chanting?
      last = @max_chant_count - 1
      @chant_count = [@chant_count + more, last].min if @chant_count < last
    elsif @ap && @ap < ATB::MAX_AP - 1
      @ap = [@ap + more, ATB::MAX_AP - 1].min
    end
  end
end

#==============================================================================
# ** Events: bonfires, dying, getting your souls back
#==============================================================================
class Game_Interpreter
  # A bonfire takes your flasks and gives you as many as a variable says.
  # Nothing else in the game gives flasks that way.
  alias eclipse_command_126 command_126
  def command_126
    eclipse_command_126
    return unless TheEclipse::FLASKS.include?(@params[0]) && @params[1] == 0 && @params[2] == 1 && TheEclipse.on?
    if TheEclipse.on?(:HEALING)
      full = $game_variables[@params[3]]
      extra = full - TheEclipse.flasks(full)
      $game_party.lose_item($data_items[@params[0]], extra) if extra > 0
    end
    return unless @params[0] == TheEclipse::FLASKS[0]
    dream = TheEclipse.on?(:WORDS) && TheEclipse.step >= 3 ? TheEclipse.next_dream : nil
    TheEclipse.rested
    eclipse_box(dream, 1) if dream
  end

  # A message of our own: on a dimmed screen, or with a face.
  def eclipse_box(lines, background = 0, face = nil, index = 0, name = nil)
    wait_for_message
    $game_message.face_name  = face || ""
    $game_message.face_index = index
    $game_message.background = background
    $game_message.position   = background == 1 ? 1 : 2
    $game_temp.direct_show_name = name if name && $game_temp.respond_to?(:direct_show_name=)
    lines.each { |l| $game_message.add(l) }
    wait_for_message
  end

  #--------------------------------------------------------------------------
  # * What people say
  #--------------------------------------------------------------------------
  alias eclipse_command_101 command_101
  def command_101
    return eclipse_command_101 unless EclipseWords.on?
    eclipse_talk
    texts = []
    n = @index + 1
    while @list[n] && @list[n].code == 401
      texts << @list[n].parameters[0].to_s
      n += 1
    end
    new = texts.empty? ? nil : EclipseWords.instead(texts[0], @map_id, @event_id)
    new ||= texts.map { |t| EclipseWords.big(t) || t } if texts.any? { |t| EclipseWords.big(t) }
    return eclipse_command_101 unless new
    wait_for_message               # so nobody else's text is taken for this one
    $game_message.eclipse_swap(new, texts.size)
    eclipse_command_101
  end

  # Something extra when you talk to someone again: once until you rest or
  # the light changes, and not the first time you meet.
  def eclipse_talk
    return if @eclipse_talked || @depth != 0 || @event_id.to_i <= 0 || $game_party.in_battle
    @eclipse_talked = true
    event = $game_map.events[@event_id]
    return unless event && event.trigger == 0
    face, index = @params[0].to_s, @params[1]
    name = $game_temp.respond_to?(:direct_show_name) ? $game_temp.direct_show_name.to_s : ""
    key  = EclipseWords.talk.key?(face) ? face : name
    boxes = EclipseWords.talk[key] or return
    met = $game_system.instance_variable_get(:@eclipse_met) || {}
    light = TheEclipse.step >= TheEclipse::STEPS ? 2 : TheEclipse.step >= 2 ? 1 : 0
    now = [TheEclipse.kept(:@eclipse_talk_round), light]
    before = met[key]
    met[key] = now
    $game_system.instance_variable_set(:@eclipse_met, met)
    return if before.nil? || before == now
    eclipse_box(boxes[light], @params[2], face, index, name.empty? ? nil : name)
    $game_temp.direct_show_name = name unless name.empty?
  end

  alias eclipse_words_clear clear
  def clear
    eclipse_words_clear
    @eclipse_talked = false
  end

  alias eclipse_command_117 command_117
  def command_117
    if TheEclipse.on?
      TheEclipse.died if TheEclipse::DEATHS.include?(@params[0])
      EclipseBanner.show("Your strength returns") if @params[0] == TheEclipse::RETRIEVAL && TheEclipse.restore
    end
    eclipse_command_117
  end
end

class Game_Message
  # The next lines the game adds are left out, and these are said instead.
  def eclipse_swap(lines, count)
    @eclipse_lines, @eclipse_left = lines, count
  end

  alias eclipse_add add
  def add(text)
    return eclipse_add(text) unless @eclipse_left.to_i > 0
    @eclipse_left -= 1
    lines, @eclipse_lines = @eclipse_lines, nil
    lines.each { |l| eclipse_add(l) } if lines
  end
end

class RPG::BaseItem
  alias eclipse_description description
  def description
    text = is_a?(RPG::Item) ? EclipseWords::ITEMS[id] : nil
    text && EclipseWords.on? ? text : eclipse_description
  end
end

#==============================================================================
# ** The Rage command
#==============================================================================
class Window_ActorCommand < Window_Command
  alias eclipse_make_command_list make_command_list
  def make_command_list
    eclipse_make_command_list
    return unless @actor && @actor.equal?(TheEclipse.hero) && TheEclipse.on?(:RAGE)
    text = TheEclipse.rage >= 100 ? "RAGE" : "Rage #{TheEclipse.rage}%"
    add_command([text, $data_states[TheEclipse::RAGE_STATE].icon_index], :eclipse_rage, TheEclipse.rage >= 100)   # [name, icon], as the game's commands
    set_position if BattleCommand_Custom::ACTOR_MODE >= 2     # one row taller
  end
end

#==============================================================================
# ** The Feast: attacks while the sun is gone
#==============================================================================
module TheEclipse
  # The fights this map's own wandering enemies would start. No bosses, and
  # only ones you could run from.
  def self.feast_troops
    return @troops if @troops_map == $game_map.map_id
    @troops_map = $game_map.map_id
    @troops = $game_map.events.values.map { |e|
      e.eclipse_pages.map { |page|
        next unless page.trigger == 2 || page.trigger == 1
        page.list.select { |c| c.code == 301 && c.parameters[2] && c.parameters[3] }.map { |c|
          c.parameters[0] == 0 ? c.parameters[1] : c.parameters[0] == 2 ? $game_map.encounter_list.map { |x| x.troop_id } : nil   # 2 = the map's own list
        }
      }
    }.flatten.compact.uniq.select { |id| $data_troops[id] && $data_troops[id].members.none? { |m| boss?(Game_Enemy.new(0, m.enemy_id)) } }
  end

  def self.feast_step
    return unless on?(:FEAST) && step >= STEPS
    return if $game_map.interpreter.running? || $game_message.busy? || $game_player.vehicle || $game_player.stealth?
    @feast_left ||= FEAST_STEPS / 2 + rand(FEAST_STEPS)
    @feast_left -= 1
    return if @feast_left > 0 || feast_troops.empty?
    @feast_left = nil
    $game_map.interpreter.setup(feast_list(feast_troops[rand(feast_troops.size)]))
  end

  # The same commands a map enemy has: a fight, and the game's own death.
  def self.feast_list(troop)
    lines = EclipseWords::FEAST[rand(EclipseWords::FEAST.size)]
    list = [[250, 0, RPG::SE.new("Darkness3", 90, 60)], [224, 0, Color.new(120, 0, 0, 200), 30, false],
            [101, 0, "", 0, 1, 1]] + lines.map { |l| [401, 0, l] } +
           [[301, 0, 0, troop, true, true], [601, 0], [0, 1], [602, 0], [0, 1], [603, 0], [117, 1, DEATHS[0]], [0, 1], [604, 0], [0, 0]]
    list.map { |code, indent, *params| RPG::EventCommand.new(code, indent, params) }
  end

  # Shown once, the first time you're free to walk with this switched on.
  def self.intro
    return if kept(:@eclipse_intro) > 0 || !EclipseWords.on?
    return if $game_map.interpreter.running? || $game_message.busy? || $game_player.transfer? || $game_player.moving?
    keep(:@eclipse_intro, 1)
    list = [[250, 0, RPG::SE.new("Darkness3", 80, 50)]]
    EclipseWords::INTRO.each { |box| list << [101, 0, "", 0, 1, 1]; box.each { |l| list << [401, 0, l] } }
    list << [0, 0]
    $game_map.interpreter.setup(list.map { |code, indent, *params| RPG::EventCommand.new(code, indent, params) })
  end

  def self.next_dream
    n = kept(:@eclipse_dreams)
    return nil if n >= EclipseWords::DREAMS.size
    keep(:@eclipse_dreams, n + 1)
    EclipseWords::DREAMS[n]
  end

  # How near the nearest enemy that hunts is: 0.0 (far) to 1.0 (next to you).
  def self.danger
    near = $game_map.events.values.select { |e| e.symbol_encount && !e.eclipse_erased? }.map { |e|
      e.distance_x_from($game_player.x).abs + e.distance_y_from($game_player.y).abs
    }.min
    near ? [1.0 - (near - 1) / 9.0, 0.0].max : 0.0
  end
end

class Game_Player < Game_Character
  alias eclipse_increase_steps increase_steps
  def increase_steps
    eclipse_increase_steps
    TheEclipse.feast_step
  end
end

#==============================================================================
# ** Shops and saving
#==============================================================================
class Window_ShopBuy < Window_Selectable
  alias eclipse_price price
  def price(item)
    n = eclipse_price(item)
    n && TheEclipse.price(n)
  end
end

class Window_MenuCommand < Window_Command
  alias eclipse_save_enabled save_enabled
  def save_enabled
    eclipse_save_enabled && (!TheEclipse.on?(:SAVE_AT_BONFIRES) || TheEclipse.by_bonfire?)
  end
end

#==============================================================================
# ** Enemies on the map
#==============================================================================
class Game_Event < Game_Character
  def eclipse_pages;   @event.pages; end
  def eclipse_erased?; @erased;      end

  alias eclipse_reaction_distance reaction_distance
  def reaction_distance
    n = eclipse_reaction_distance
    @reaction_distance > 0 && TheEclipse.on?(:HUNT) ? n + 2 : n
  end

  alias eclipse_start_forming start_forming
  def start_forming
    eclipse_start_forming
    eclipse_hurry
  end

  alias eclipse_reaction_movement reaction_movement
  def reaction_movement
    @eclipse_reacting = true
    eclipse_reaction_movement
  ensure
    @eclipse_reacting = false
    eclipse_hurry
  end

  # Between walking (4) and your running (5).
  def eclipse_hurry
    @move_speed = @reaction_after_speed + 0.5 if @reaction_after_speed.between?(1, 4) && TheEclipse.on?(:HUNT)
  end
end

#==============================================================================
# ** EclipseSky - the dark around you, and the sun in the corner
#==============================================================================
class EclipseSky
  DARK_Z = 40   # over the map, under weather, messages and the other mods
  SUN_Z  = 61
  RINGS  = 48
  SUN    = 48   # size of its picture

  def initialize
    @fade = 0
  end

  def update
    update_dark
    update_sun
    update_mark
    update_ash
  end

  def quiet?
    !$game_map.interpreter.running? && !$game_message.busy?
  end

  def update_dark
    want = !TheEclipse.on?(:DARKNESS) ? 0 : quiet? ? 255 : 90   # light enough to watch a scene
    @fade += [[want - @fade, -8].max, 8].min
    if @fade <= 0
      @dark.visible = false if @dark
      return
    end
    unless @dark
      @dark = Sprite.new
      @dark.z = DARK_Z
      @dark.ox, @dark.oy = Graphics.width, Graphics.height
    end
    if @dark_step != TheEclipse.step
      @dark_step = TheEclipse.step
      @dark.bitmap.dispose if @dark.bitmap
      @dark.bitmap = draw_dark(300 - 28 * @dark_step, 150 + 13 * @dark_step)
    end
    @dark.x = $game_player.screen_x
    @dark.y = $game_player.screen_y - 16
    @dark.opacity = @fade
    @dark.visible = true
  end

  # Twice the screen's size, with a soft hole in the middle.
  def draw_dark(radius, alpha)
    w, h = Graphics.width, Graphics.height
    b = Bitmap.new(w * 2, h * 2)
    b.fill_rect(0, 0, w * 2, h * 2, Color.new(6, 0, 10, alpha))
    RINGS.times do |i|     # from the edge to the middle
      r = radius * (RINGS - i) / RINGS
      a = [alpha * (r - radius * 0.3) / (radius * 0.7), 0].max
      disc(b, w, h, r, Color.new(6, 0, 10, a))
      break if a <= 0
    end
    b
  end

  # Replaces what's there, one strip of rows at a time.
  def disc(b, cx, cy, r, color, strip = 2)
    y = -r
    while y < r
      half = Math.sqrt([r * r - y * y, 0].max).to_i
      b.fill_rect(cx - half, cy + y, half * 2, strip, color) if half > 0
      y += strip
    end
  end

  def update_sun
    unless TheEclipse.on?(:SUN) && quiet?
      @sun.visible = false if @sun
      return
    end
    unless @sun
      @sun = Sprite.new
      @sun.z = SUN_Z
      @sun.x = @sun.y = 6
      @sun.bitmap = Bitmap.new(SUN, SUN)
    end
    if @sun_step != TheEclipse.step
      @sun_step = TheEclipse.step
      draw_sun(@sun.bitmap, @sun_step)
    end
    @sun.visible = true
  end

  def draw_sun(b, step)
    b.clear
    c, gone = SUN / 2, step == TheEclipse::STEPS
    glow = gone ? [210, 30, 30] : [255, 170 - step * 20, 60]
    6.times { |i| disc(b, c, c, 23 - i, Color.new(glow[0], glow[1], glow[2], 14 + i * (gone ? 30 : 18)), 1) }
    disc(b, c, c, 16, Color.new(255, 225 - step * 18, 120 - step * 14), 1)
    return if step == 0
    # The moon slides in from the right; only what covers the sun is drawn.
    away = (TheEclipse::STEPS - step) * 32 / TheEclipse::STEPS
    (-16...16).each do |y|
      half = Math.sqrt(256 - y * y).to_i
      from, to = [away - half, -half].max, [away + half, half].min
      b.fill_rect(c + from, c + y, to - from, 1, Color.new(12, 6, 16)) if to > from
    end
  end

  def dispose
    [@dark, @sun, @mark].compact.each do |s|
      s.bitmap.dispose if s.bitmap
      s.dispose
    end
    @ash.each { |s| s.dispose } if @ash
    @ash_bitmaps.each { |b| b.dispose } if @ash_bitmaps
    @ash = nil
  end

  #--------------------------------------------------------------------------
  # * The Mark, under the sun: three cuts through a ring. It burns brighter
  #   the closer something is that hunts you.
  #--------------------------------------------------------------------------
  def update_mark
    unless TheEclipse.on?(:MARK) && quiet?
      @mark.visible = false if @mark
      return
    end
    unless @mark
      @mark = Sprite.new
      @mark.z = SUN_Z
      @mark.x, @mark.y = 14, TheEclipse.on?(:SUN) ? 58 : 10
      @mark.bitmap = draw_mark(32)
    end
    @frame = @frame.to_i + 1
    @danger = TheEclipse.danger if @danger.nil? || @frame % 10 == 0
    beat = Math.sin(@frame * (0.05 + 0.25 * @danger)).abs
    @mark.opacity = 60 + (60 * beat + 135 * @danger).to_i
    @mark.visible = true
  end

  def draw_mark(size)
    b, c = Bitmap.new(size, size), size / 2
    red = Color.new(200, 20, 20)
    disc(b, c, c, c - 1, red, 1)
    disc(b, c, c, c - 4, Color.new(0, 0, 0, 0), 1)
    [-8, 0, 8].each_with_index do |x, i|          # the cuts: slanted, thin at both ends
      long = i == 1 ? size : size - 8
      long.times do |y|
        wide = [1 + [y, long - 1 - y].min / 4, 4].min
        b.fill_rect(c + x + (long / 2 - y) / 4 - wide / 2, (size - long) / 2 + y, wide, 1, red)
      end
    end
    b
  end

  #--------------------------------------------------------------------------
  # * Ash, with embers in it once the sun is low
  #--------------------------------------------------------------------------
  ASH = 26

  def update_ash
    unless TheEclipse.on?(:LOOK)
      @ash.each { |s| s.visible = false } if @ash
      return
    end
    unless @ash
      @ash_bitmaps = [[150, 145, 150], [110, 105, 112], [230, 70, 30]].map { |rgb| b = Bitmap.new(3, 3); b.fill_rect(0, 0, 3, 3, Color.new(*rgb)); b }
      @ash = Array.new(ASH) { |i|
        s = Sprite.new
        s.z = 45
        s.x, s.y = rand(Graphics.width), rand(Graphics.height)
        s.zoom_x = s.zoom_y = [0.7, 1.0, 1.4][i % 3]
        s
      }
      @drift = Array.new(ASH) { rand(100) }
    end
    @sway = @sway.to_i + 1
    lit = TheEclipse.step
    @ash.each_with_index do |s, i|
      s.visible = i < 10 + lit * 3 + 1
      next unless s.visible
      s.bitmap = @ash_bitmaps[i % 5 < lit - 2 ? 2 : i % 2]
      s.opacity = @fade > 200 || !TheEclipse.on?(:DARKNESS) ? 200 : 110
      s.y += 1 if (@sway + i) % (3 - i % 3) == 0
      s.x += (Math.sin((@sway + @drift[i] * 7) * 0.03) * 1.5).round if @sway % 2 == 0
      if s.y > Graphics.height
        s.y = -4
        s.x = rand(Graphics.width)
      end
    end
  end
end

class Scene_Map < Scene_Base
  alias eclipse_update update
  def update
    eclipse_update
    return if scene_changing?
    @eclipse_sky ||= EclipseSky.new
    @eclipse_sky.update
    EclipseBanner.update
    EclipseWords.apply
    TheEclipse.intro if TheEclipse.on?
    EclipseInk.update
  end

  alias eclipse_terminate terminate
  def terminate
    eclipse_terminate
    @eclipse_sky.dispose if @eclipse_sky
    @eclipse_sky = nil
    EclipseBanner.hide
    EclipseInk.clear
  end
end

#==============================================================================
# ** EclipseBanner - a line on the map that fades out after ~3 seconds.
#    Waits until you're back on the map and nobody is talking.
#==============================================================================
module EclipseBanner
  HEIGHT = 36
  Y      = 60
  FRAMES = 180

  def self.show(text)
    hide
    @text, @timer = text, FRAMES
  end

  def self.update
    return unless @timer && @timer > 0
    if $game_map.interpreter.running? || $game_message.busy?
      @sprite.visible = false if @sprite
      return
    end
    draw unless @sprite
    @timer -= 1
    @sprite.visible = true
    @sprite.opacity = [255, @timer * 8].min
    hide if @timer <= 0
  end

  def self.draw
    @sprite = Sprite.new
    @sprite.z = 10000
    b = @sprite.bitmap = Bitmap.new(Graphics.width - 120, HEIGHT)
    b.fill_rect(0, 0, b.width, HEIGHT, Color.new(20, 0, 8, 190))
    b.fill_rect(0, HEIGHT - 2, b.width, 2, Color.new(190, 50, 40))
    b.font.size = 22
    b.font.color = Color.new(255, 205, 160)
    b.draw_text(8, 0, b.width - 16, HEIGHT - 2, @text, 1)
    @sprite.x, @sprite.y = 60, Y
  end

  def self.hide
    return unless @sprite
    @sprite.bitmap.dispose
    @sprite.dispose
    @sprite = nil
  end
end

#==============================================================================
# ** Colors: toward ink and blood as the sun goes
#==============================================================================
module TheEclipse
  def self.stain(tone, gray)
    n = step
    tone.set([tone.red + 6 + 5 * n, 255].min, [tone.green - 12 - 5 * n, -255].max,
             [tone.blue - 10 - 4 * n, -255].max, [tone.gray, gray].max)
  end

  def self.black_sun?; on?(:LOOK); end
end

class Spriteset_Map
  alias eclipse_update_viewports update_viewports
  def update_viewports
    eclipse_update_viewports
    TheEclipse.stain(@viewport1.tone, 80 + 22 * TheEclipse.step) if TheEclipse.on?(:LOOK)
  end
end

class Window_Base < Window
  alias eclipse_update_tone update_tone
  def update_tone
    TheEclipse.on?(:LOOK) ? self.tone.set(38, -34, -30) : eclipse_update_tone
  end
end

#==============================================================================
# ** A black sun over every fight
#==============================================================================
class Spriteset_Battle
  alias eclipse_create_battleback2 create_battleback2
  def create_battleback2
    eclipse_create_battleback2
    return unless TheEclipse.on?(:LOOK)
    @eclipse_sun = Sprite.new(@viewport1)
    @eclipse_sun.bitmap = EclipseInk.black_sun(110, 0.4 + 0.12 * TheEclipse.step)
    @eclipse_sun.ox = @eclipse_sun.oy = @eclipse_sun.bitmap.width / 2
    @eclipse_sun.x, @eclipse_sun.y, @eclipse_sun.z = Graphics.width / 2, 120, 2
  end

  alias eclipse_update_viewports update_viewports
  def update_viewports
    eclipse_update_viewports
    TheEclipse.stain(@viewport1.tone, 50 + 10 * TheEclipse.step) if TheEclipse.on?(:LOOK)
    return unless @eclipse_sun
    @eclipse_beat = @eclipse_beat.to_i + 1
    @eclipse_sun.opacity = 225 + (Math.sin(@eclipse_beat * 0.04) * 30).to_i
  end

  alias eclipse_dispose dispose
  def dispose
    if @eclipse_sun
      @eclipse_sun.bitmap.dispose
      @eclipse_sun.dispose
      @eclipse_sun = nil
    end
    eclipse_dispose
  end
end

#==============================================================================
# ** EclipseInk - what's drawn over a fight: slashes, blood, red edges
#==============================================================================
module EclipseInk
  Z = 48

  # The sun's disc with a ragged ring of light around it.
  def self.black_sun(size, strength)
    b, c = Bitmap.new(size * 2, size * 2), size
    draw = lambda { |r, color| (-r...r).each { |y| h = Math.sqrt(r * r - y * y).to_i; b.fill_rect(c - h, c + y, h * 2, 1, color) if h > 0 } }
    20.times { |i| draw.call((size * (1.0 - 0.021 * i)).to_i, Color.new(170 + i * 4, 20 + i * 4, 16, (i * i * 0.55 * strength).to_i)) }
    48.times do |i|          # rays, long and short by turns
      a, long = i * Math::PI / 24, [30, 12, 20, 9][i % 4]
      long.times { |d| r = size * 0.56 + d; b.fill_rect((c + Math.cos(a) * r).to_i, (c + Math.sin(a) * r).to_i, 2, 2, Color.new(255, 170, 110, (230 - d * 7) * [strength + 0.2, 1].min)) }
    end
    draw.call((size * 0.56).to_i, Color.new(255, 190, 130, 255 * [strength + 0.1, 1].min))
    draw.call((size * 0.53).to_i, Color.new(4, 0, 6))
    b
  end

  def self.slash
    @slash_time = 12
  end

  def self.spatter
    @blood_time = 70
    @blood_new = true
  end

  def self.update
    update_slash
    update_blood
    update_edges
  end

  # A white cut with a black edge, corner to corner.
  def self.update_slash
    return unless @slash_time.to_i > 0
    unless @slash
      @slash = Sprite.new
      @slash.z = Z + 1
      w, h = Graphics.width, Graphics.height
      b = @slash.bitmap = Bitmap.new(w, h)
      (0...h).step(2) do |y|
        t = (y - h / 2) / (h / 2.0)              # -1 at the top, 1 at the bottom
        thick = (20 * (1 - t * t)).to_i
        x = (w - 40 - y * (w - 80) / h - 34 * (1 - t * t)).to_i
        b.fill_rect(x - thick - 5, y, thick * 2 + 10, 2, Color.new(0, 0, 0, 235))
        b.fill_rect(x - thick, y, thick * 2, 2, Color.new(255, 250, 245))
      end
    end
    if @slash_time == 12
      @slash_flip = !@slash_flip
      @slash.mirror = @slash_flip
    end
    @slash_time -= 1
    @slash.opacity = @slash_time > 7 ? 255 : @slash_time * 32
    @slash.visible = @slash_time > 0
  end

  def self.update_blood
    return unless @blood_time.to_i > 0
    unless @blood
      @blood = Sprite.new
      @blood.z = Z
      @blood.bitmap = Bitmap.new(Graphics.width, Graphics.height)
    end
    if @blood_new
      @blood_new = false
      b = @blood.bitmap
      b.clear
      cx, cy, way = 120 + rand(Graphics.width - 240), 110 + rand(130), rand(2) * 2 - 1
      34.times do |i|
        far = i * 6 + rand(20)
        x, y, r = cx + way * far, cy + (rand(2 * far + 40) - far - 20) / 2, [16 - i / 3 + rand(5), 2].max
        color = Color.new(95 + rand(50), 0, 6, 235)
        (-r...r).each { |d| h = Math.sqrt(r * r - d * d).to_i; b.fill_rect(x - h, y + d, h * 2, 1, color) if h > 0 }
        b.fill_rect(x - 1, y, 2, r + rand(40), color) if i % 5 == 0      # a drip
      end
    end
    @blood_time -= 1
    @blood.opacity = [@blood_time * 6, 230].min
    @blood.visible = @blood_time > 0
  end

  # Below a third of your HP the edges go red, and beat.
  def self.update_edges
    me = TheEclipse.hero
    low = TheEclipse.on?(:BLOOD) && me && me.alive? && me.hp * 3 <= me.mhp
    unless low
      @edges.visible = false if @edges
      return
    end
    unless @edges
      @edges = Sprite.new
      @edges.z = Z - 1
      w, h = Graphics.width, Graphics.height
      b = @edges.bitmap = Bitmap.new(w, h)
      25.times do |i|
        d, color = i * 4, Color.new(120, 0, 0, 170 - i * 170 / 25)
        b.fill_rect(d, d, w - d * 2, 4, color)
        b.fill_rect(d, h - d - 4, w - d * 2, 4, color)
        b.fill_rect(d, d + 4, 4, h - d * 2 - 8, color)
        b.fill_rect(w - d - 4, d + 4, 4, h - d * 2 - 8, color)
      end
    end
    @beat = @beat.to_i + 1
    @edges.opacity = 150 + (Math.sin(@beat * 0.09) * 90).to_i
    @edges.visible = true
  end

  def self.clear
    [@slash, @blood, @edges].compact.each do |s|
      s.bitmap.dispose
      s.dispose
    end
    @slash = @blood = @edges = nil
    @slash_time = @blood_time = 0
  end
end

class Scene_Battle < Scene_Base
  alias eclipse_ink_update_basic update_basic
  def update_basic
    eclipse_ink_update_basic
    EclipseInk.update
  end

  alias eclipse_terminate terminate
  def terminate
    eclipse_terminate
    EclipseInk.clear
  end
end

#==============================================================================
# ** The title screen
#==============================================================================
class Scene_Title < Scene_Base
  alias eclipse_create_foreground create_foreground
  def create_foreground
    eclipse_create_foreground
    return unless TheEclipse.on?(:LOOK)
    @sprite1.tone = Tone.new(30, -50, -45, 200)
    @sprite2.tone = Tone.new(30, -50, -45, 200) unless @sprite2.equal?(@sprite1)
    @eclipse_sun = Sprite.new
    @eclipse_sun.bitmap = EclipseInk.black_sun(170, 0.9)
    @eclipse_sun.ox = @eclipse_sun.oy = 170
    @eclipse_sun.x, @eclipse_sun.y, @eclipse_sun.z = Graphics.width / 2, 130, 50
    @eclipse_title = Sprite.new
    @eclipse_title.z = 101
    b = @eclipse_title.bitmap = Bitmap.new(Graphics.width, 40)
    b.font.size = 26
    b.font.color = Color.new(225, 60, 45)
    b.draw_text(0, 0, b.width, 40, "T H E   E C L I P S E", 1)
    @eclipse_title.y = 142
  end

  alias eclipse_dispose_foreground dispose_foreground
  def dispose_foreground
    eclipse_dispose_foreground
    [@eclipse_sun, @eclipse_title].compact.each do |s|
      s.bitmap.dispose
      s.dispose
    end
  end
end

#==============================================================================
# ** The music sinks, and more when the sun is gone
#==============================================================================
class << Audio
  alias eclipse_bgm_play bgm_play
  def bgm_play(name, volume = 100, pitch = 100, *rest)
    low = $game_system && TheEclipse.on?(:MUSIC) ? (TheEclipse.step >= TheEclipse::STEPS ? 78 : 90) : 100
    eclipse_bgm_play(name, volume, pitch * low / 100, *rest)
  end
end

#==============================================================================
# ** EclipseWords - what people, bosses and the game itself say.
#    All of it is written for this mod. To change a line, change the text here:
#    up to 4 lines a box, about 50 letters each (40 next to a face).
#==============================================================================
module EclipseWords
  # The first line of a message in the game (after "= "), and what is said
  # instead. "10:2" in front: only in map 10, event 2.
  REWRITTEN = <<'TEXT'
= 「Hey, you came here too? Nah, I guess was
「You walked here? No. You were dropped here, the way
 a hound drops what it's done chewing.」

= 「No worries, this isn't the netherworld.
「This isn't hell. Hell would be simpler.
 Only those who've lost the road end up here,
 and you've lost more than that, by the look of you.」

= 「…I see. Seems like there's something you
「…That Mark on your skin. It bleeds, doesn't it?
 Then something out there has already been
 promised your flesh.」

= 「Maybe you're hoping to save the world,
「Perhaps you'll save the world. Perhaps you'll just
 drag your iron through it until one of you breaks.
 It's the same to me.」

= 「But if you've got Souls to trade, I'll help you.
「Bring me Souls and I'll beat them into you, like a
 smith at a blade. Stay in this forest as long as
 you like. The sun still reaches it.」

= 「Though I gotta warn you that there are demonbeasts
「Out there the sun is being eaten, and every kill you
 make takes another bite. You're undead, so you won't
 die. You'll only be torn apart. Again and again, haha.」

= 10:2 「Need something?」
「Come to be sharpened?」

= 「I'll pray for Souls to protect you.」
「I'll pray. Don't mistake it for help.」

= 「The ｆog turning humans into demonbeasts……
「The fog makes beasts of men. The Eclipse only shows
 what was under the skin all along.
 In here, the light still holds both of them back.」

= 「So those who are here are safe.
「So those who are here are safe.
 Except from each other. Except from you, haha.」

= 「It seems the castle gate of the Lost Empire
「The castle gate of the Lost Empire stands open.
 Something inside has smelled you coming.」

= 「Now there's only Demonic Princess Cinderella
「Only Demonic Princess Cinderella is left.
 Lift that iron one more time. Good luck.」

= 「Haha……huh, an undead?」
「Haha……another one with the Mark?」

= 「You too came to laugh at me?
「Come to look at a man who stopped struggling?
 Look, then. It's quiet down here.」

= 「What is it…you're still here?」
「Still on your feet? Give it time.」

= 「……I lost all of my comrades trying to reach it.
「……I had comrades. We swore to fall together.
 Then the sun went black, and they did. All of them.
 I'm the only one who broke the oath.」

= 「Well, I'll pray for you to give a good fight
「When the sky goes dark, run.
 You won't, though. I can see that much.」

= 「You'd better stop now…
「Put that iron down. You can't cut a hole in the sky…
 But if you have to try, then try for us too.」

= 「Unbelievable…… Forgive me, you have my respect.
「Four of them……with nothing but that lump of iron.
 You kept struggling, and the thing that gave way
 wasn't you. I didn't know that could happen.」

= 「……Perhaps I shouldn't be giving up either.」
「……My sword must still be around here somewhere.」

= 「You, who?」
「You, who? Smell of blood. Much blood.」

= 「Want weapon strong?
「Pretty sword break. Give ore.
 I make iron that not care what it hit.」

= 「Make weapon strong?」
「More iron on blade?」

= 「Come again. I wait. Always.」
「Swing hard. Come back. I wait.」

= 「Pleased to meet you, unknown traveler…
「Pleased to meet you, trave……
 Ah. A Mark. So that's what the crows are
 so loud about. And an undead, too.」

= 「Well, no matter. If you commit sins, visit me.
「Well, no matter. Sins I can wash off you, for Souls.
 That thing on your skin, I can't.」

= 「You haven't committed any sins yet.
「Not one sin on you, and still you were Marked.
 Splendid. The heavens have terrible handwriting……」

= 「Regrettable, but you do not have enough Souls.」
「Regrettable. Mercy has a price, and you're short.」

= 11:18 「Looking for something?」
「Looking for something? Buy it before dark.」

= 「Thank you for your continued patronage.」
「Come again. Once the sun's gone, coin is only good
 for laying on a dead man's eyes.」

= 「Y-you…you there…!
「Y-you there……! Is it still dark out?
 I beg you……don't leave me to them……」

= 「Please hurry……I feel death coming……
「Please hurry……I can hear them licking the walls……
 Cough…kha…」

= 「I, I'm saved…
「I, I'm saved……
 Haha, so there's a man left under all that blood.
 Live long. Somebody ought to.」

= 「Didn't expect to find demonbeasts in a disused
「The lamps went out one by one, and something was
 always standing where the last one had been……」

= 「But since you're an undead, you have
「You're undead, so the fog can't hurt you.
 But that Mark… It's like you're
 ringing a dinner bell, you know～?」

= 「Still, no enemy will slow you for long.
「Still, you always get up again.
 It's a little scary, you know?
 That's what I believe in♪」

= 10:27 「\n[1], hey there!
「\n[1], hey there!
 You're covered in blood again.
 Is any of it yours?」

= 11:15 「What about me?
「What about me? I keep Souls for people
 who expect to die. Business has been
 wonderful since the sky broke.」

= 「If you're scared to lose your Souls,
「Leave your Souls with me, if you're
 scared to lose them. The dark can't eat
 what it can't find.」

= 「Holy Forest only those who lost their
「Only those who lost their way can
 reach the Holy Forest… Then the Eclipse
 has taken that from me as well…?」

= 「Been a while since I've been here……
「Been a while since I've been here……
 The sky's rotting and the fairies are
 still annoying. Good to know.」

= 10:28 「Oh, it's you. What's the matter?」
「Oh, it's you. You look like something
 the Eclipse chewed and spat out.」

= 「If there's someone you want dead……
「If there's someone you want dead……
 point. I'll cut.」

= 10:29 「Welcome back, Master.」
「Welcome back, Master. I have hot water
 and a needle ready.
 Please, hold still this time.」

= 「Hello. The tranquility of this forest is
「Hello. How quiet it is here.
 One could almost forget the sky.」

= 「So many in this country suffer…
「So many in this country pray for dawn…
 I pray with them. Lately, only the
 crows have answered……」

= 「But why did it go this way…」
「Then one noon the sun went out, and nobody I had
 dined with still wore a human face.」

= 「Oh, an adventurer?
「Oh, an adventurer? That's a heavy blade to drag
 through a forest of trash.」

= 「Once I find him, he's dead for sure…
「One throat. That's all I still ask of this world.
 One throat, in green… Hehehe…」

= 「No worries. I'm a good-natured skeleton.
「No worries. The dead worth fearing still have some
 meat on them. I'm only bones, kuhuhu.」

= 「Hmm…? You……ah, still fine, are you?」
「Hmm…? You……Marked, and still walking?」

= 「Were you a scoundrel, I would've taken your soul…
「A shame. Something bigger than the Black Trial has
 already bitten you. I don't eat leftovers……
 Kekeke……」

= 「Hmm……to think I'd meet a decent human being
「Hmm……a human being, under this sky.
 A decent one, even. I exclude myself.」

= 「Oh, a bum.
「Oh, a bum. And it's bleeding on my roots.
 You've come just at the right time.」

= 「Oh, let's go on a picnic next.
「Oh, let's go on a picnic next.
 When the sun comes back, okay?
 It's only sleeping.」

= \c[2]You sense a black presence……\c[0]
\c[2]The Mark burns. Something has come for it……\c[0]

= Dense fog wraps the path……
Dense fog wraps the path……
Something in it is breathing.

= 15:7 You've met death \V[39] times.
They have torn you apart \V[39] times.
You got up \V[39] times.
TEXT

  # What people add when you talk to them again: with the sun up, fading and
  # gone. The key is the name of their face, or the name the game gives them.
  TALK = <<'TEXT'
@ ri-hu
「I counted the stars last night.
 There were fewer. Something's walking
 around up there, eating them.」

「It's getting darker, \n[1].
 Rest at a fire, okay? Not for you.
 For the sun.」

「Don't look up. Please. I looked,
 and it blinked.」

@ gu-su
「I sold a lantern to a man who told me
 he wasn't afraid of the dark.
 I got the lantern back this morning.」

「My rates go up as the sun goes down.
 It's nothing personal. I'm terrified.」

「Shh! No ledgers, no coin, no noise……
 They count things, out there.
 They're counting us.」

@ jnnu
「A knight's oath means the most when
 nobody is left to hold her to it.
 I still hold myself to mine.」

「Stand behind my banner, Sir \n[1].
 In this light it looks black, I know.
 It isn't.」

「They're singing. Can you hear it?
 I've led men into battle, and not one
 of them ever sounded that happy.」

@ doro
「I went through every book on eclipses
 I own. They end after seven minutes.
 This one is on its third week.」

「That Mark isn't a curse. Curses can be
 lifted. It's a receipt.」

「If you hear my voice out there tonight,
 and I'm not next to you, cut it down.
 Don't talk to it first.」

@ miranda
「You're getting heavier…… Your steps.
 Something else is walking in them……
 I like it.」

「Good dark…… Good night for work.」

「So many…… Even I can't count them.
 Take the left. I'll take the rest……」

@ biku
「I mended your cloak again, Master.
 There's more thread in it now than
 cloak.」

「Your hand is shaking, Master.
 Put the sword down for one cup of tea.
 It will still be there. It always is.」

「I've barred the windows and laid the
 table for everyone. Please make sure
 I haven't set too many places.」

@ kata
「Faith isn't knowing the sun will rise.
 It's lighting a candle anyway.」

「May I see the Mark? ……It's warm.
 It shouldn't be warm.」

「Kneel with me a moment. Not to beg.
 Only so they see that we still can.」

@ eruma
「Elma has one match left. Elma is saving
 it for when it's really, really dark.」

「\n[1], it's dark now. Is it dark
 enough yet? ……No. Elma can wait.」

「Elma lit the match. ……Don't tell
 Elma what you see behind you.」

@ aka
「The wolf in the story always came at
 night. Now it's always night.
 So where is he?」

「Your eyes changed. They look like his.」

「What big teeth the sky has.」

@ 祈り主
「You smell of iron. Good. The day you stop,
 I'll know which side of the feast you ended up on.」

「The sun's going. Funny, isn't it? You kill monsters,
 and it's the light that pays for it.」

「Hear that chewing? Even I lower my voice for it.
 Go sit by a fire, undead. Now.」

@ 心折れた勇者
「I dream about my comrades every night. They're all
 at one table, and they've saved me a chair.」

「It was just like this. The birds stopped first.
 Then the horses.」

「There! There, in the tree line! That's my captain!
 That's his armor…… That's not how arms bend……」

@ 鍛冶屋ロプス
「Sword chipped. You hit bone? Big bone?
 ……Good.」

「Fire burn low when sun go. Rops hit harder.」

「Something knock on door. Rops not open.
 Rops have no door.」

@ 教戒師エズワルド
「The Black Trial weighs souls. Whoever put that Mark
 on you doesn't weigh anything. It only eats.」

「Even my superiors are indoors tonight. Think about
 what that means for a moment, traveler.」

「Sins, at a time like this? Ha……
 Tonight I'd absolve the devil if he stood guard.」

@ 名も無き商人
「Oil, rope, bandages. Nobody buys flowers anymore.」

「A man paid me double for a hand mirror. He wanted
 to be sure he was still the one in it.」

「Take what you like. Just stay by the stall until
 it's light. Please.」

@ 亀騎士アダマン
「Splendid iron, that. A man could lie down in peace
 next to a blade like yours. Hahaha.」

「Darkness is honest, I say. Nobody sees what
 a knight does in it.」

「Hahaha! Hear them scream! ……Ahem.
 How dreadful. How very dreadful.」

@ 兎騎士ルミラージ
「Want some advice? Don't share a fire with a man
 who never sleeps.」

「A hare hears everything. Right now I wish
 I was a stone.」

「I'd run, but there's something fast out there,
 and it's waiting for somebody to run.」

@ 呪術師ケト
「Everybody fears turning into a skeleton. Look at me!
 No Mark, no hunger, no back pain. Kuhuhu.」

「The old bones are restless. They remember the last
 time the sky did this. They won't tell me how
 it ended.」

「Lie down and play dead, friend. It's worked for me
 for three hundred years.」

@ 放浪騎士イズ
「They used to ring the bells at noon in the Lost
 Empire. I still stop and listen for it.」

「A black sun over Mother's castle…
 Then she must see it too. I wonder if she's scared.」

「Draw your sword, friend. Stand back to back with me.
 If I start laughing, don't turn around. Strike.」

@ 陰月の騎士オーエンティウス
「Loyalty, pride, mercy. I sold them one by one to
 keep breathing. You still carry yours. Heavy?」

「A dark sky, and a man who serves only himself.
 I ought to feel at home.」

「So this is what stands above the Black Trial……
 And I was so proud of choosing the winning side.」

@ 黒の審判者ハイン
「Your soul has tooth marks. Not mine.
 I'm almost jealous, kekeke.」

「It's a bad harvest when the reaper is hiding
 in the wheat, kekeke……」

「Kekeke…ke…… Don't stand so near to me.
 They're looking at you, not at me. Keep it that way.」

@ 喋る花
「No sun, no leaves. Do something about it, bum.」

「I'm wilting, bum. Look at this petal.
 This was my good side.」

「For once I'm glad I can't walk. If I could,
 I'd be out there, following the singing.」
TEXT

  # A boss at half HP, by its name. The others take one of OTHERS.
  BOSSES = <<'TEXT'
@ Drake Helkaiser
The scales split, and there are eyes underneath.
@ Cursed Brother Hansel
「More! MORE! The sun was only the first bite!」
@ Cursed Sister Gretel
「Brother, look. It knows how to bleed. Tee-hee.」
@ Iron King
「My crown! My crown has teeth!
 Kneel! KNEEL TO IT!」
@ Hyena of Hunger
It stops circling. It isn't hunting anymore. It's praying.
@ Monster Behemoth
What was inside it stands up,
and wears the rest like a coat.
@ Knight in Armor
The armor opens. There was never anyone in there.
@ Sacrificed Patrasche
The good dog howls,
and something under the ground answers.
@ Singing Bone
The song goes on, with your voice in it.
@ Bandersnatch
It looks at the black sun, and grins as if at family.
@ Rotting Drake Helkaiser
Rot falls away. What's left was never a dragon.
@ Pumpkin Carriage
Its lid lifts. There are guests inside, and they're hungry.
@ One Who Observes
It closes its eye. Now the sky does the looking.
@ King Sinbad
「A black sea! At last! No shore on it, no shore at all!」
@ Jinn Aladdin
「Three wishes? I'll grant you one. Lie still.」
@ Donkey King
「Applaud! APPLAUD!
 Even the sun hides its face from me!」
@ Iron Hans
「I was a man once. I gave that up for less than this.」
@ Little Match Girl
「It's warm now…… Everyone is burning……
 It's so warm……」
@ Chaos Witch Dorothy
「Do you see it now? There's no road home.
 There never was. I'll burn the sky down too!」
@ Guardian Chameleon
Its skin takes on the color of the sky,
and doesn't change back.
@ Trashlord Kraken
Everything thrown away has come back,
and it remembers you.
@ Soul Lady Elisabeth
「So the Mark chose you, and not me? ……How dull.
 Come, let's find out what it saw in you.」
@ Torture Queen Elisabeth Bathory
「Scream for me. No? Then I'll teach you the scale,
 one bone at a time.」
@ Black Vanguard Lindamea
「The Trial, the law, the oath… Let the dark have them.
 I'll keep the scythe.」
@ Golden Goose
Gold runs from its eyes, and burns through the floor.
@ Holy Beast Jeanne d'Arc
She calls on heaven. The thing that answers isn't heaven.
@ Black Drake Caramille
Its shadow lifts off the ground, and has wings of its own.
@ Clock Croc
The ticking stops. It's no longer waiting for the hour.
@ Nameless Demon
It tries on a name. It's yours.
@ Beloved White Dragon Shirasu
White scales go black, one after the other, like candles.
@ Foolish Prince
「You promised she'd wake if I fed you! I FED YOU!」
@ Lord of Corruption
「Look up, Marked one. That is what a god looks like
 when it has stopped pretending.」
@ Jabberwock
Its eyes of flame go out. It sees you better this way.
TEXT

  OTHERS = [
    "It looks up at the black sun.\nThe black sun looks back.",
    "Its human shape was only ever clothing. It takes it off.",
    "It stops pretending to die.",
    "Bones break and set again, bigger.",
    "The Mark tears open. It has recognized its own.",
    "Something else finishes its scream,\nin another voice.",
  ]

  INTRO = [
    ["At noon, the sun went out."],
    ["Something behind it looked down, counted the living,",
     "and set its \\C[10]Mark\\C[0] on you.",
     "The Mark doesn't heal. It burns when they are near."],
    ["Every kill feeds the dark, and the sun sinks further.",
     "Rest at a fire, and it climbs back.",
     "Let it go out, and the \\C[10]Feast\\C[0] begins."],
    ["You still have your iron. Keep struggling."],
  ]

  # At a bonfire, one after the other, when the sun was at least half gone.
  DREAMS = [
    ["You dream of a hill, and a road, and people on it",
     "whose names you knew. You count them.",
     "There is always one too many."],
    ["You dream that you put the sword down.",
     "Your hand stays closed around it anyway."],
    ["In the dream, someone sews the Mark shut.",
     "It opens on the other side, and looks around."],
    ["You dream of a black dog asleep across your legs.",
     "It weighs as much as you do.",
     "When you wake, the grass is still pressed flat."],
    ["You dream you're a guest at the Feast.",
     "They are polite. They've kept your chair warm.",
     "You wake up hungry."],
    ["You dream of the sun as it was: small, and plain,",
     "and not looking at anybody."],
    ["The black dog again. It doesn't bite.",
     "It only wants to know what you're waiting for."],
    ["You don't dream. The fire burns low, the wind turns,",
     "and for one hour nothing in the world wants you dead.",
     "You'll remember this one the longest."],
  ]

  FEAST = [
    ["The Mark splits open. They've smelled it."],
    ["The ground is moving. No. It's hands."],
    ["The singing stops. They're right behind you."],
    ["Something says your name with a mouth full of earth."],
  ]

  # The game's big messages.
  BIG = {
    "YOU DIED"         => "THE FEAST TAKES YOU",
    "VICTORY ACHIEVED" => "YOU STILL STAND",
    "BONFIRE LIT"      => "THE DARK DRAWS BACK",
    "RETRIEVAL"        => "TORN BACK",
  }

  # The words of a battle (Vocab), with the same %s as the game's own.
  BATTLE = {
    :Emerge          => "%s crawls out of the dark!",
    :Preemptive      => "%s cuts before they can scream!",
    :Surprise        => "The Mark burned, but %s felt it too late!",
    :EscapeStart     => "%s tears loose and runs!",
    :EscapeFailure   => "But the dark had already closed behind!",
    :Victory         => "%s is still standing.",
    :Defeat          => "%s falls, and the Feast begins.",
    :ObtainGold      => "%s Souls torn loose!",
    :CriticalToEnemy => "The iron goes all the way through!!",
    :CriticalToActor => "It bites down to the bone!!",
  }

  ITEMS = {
    1  => "Restores HP, but less with every gulp in a fight.\n\"It dulls the Mark. It never quiets it.\"",
    2  => "Restores MP, but less with every gulp in a fight.\n\"Drink, and the voices agree with each other.\"",
    3  => "Restores a little HP. \"Chew it, spit it into\nthe wound, bind it, and get up.\"",
    8  => "Restores HP and MP. Can't be refilled.\n\"Someone wept over this, back when that still worked.\"",
    18 => "Returns to the last visited bonfire.\n\"Ash finds its way back to the fire. So will you.\"",
    19 => "Gives you 1 Sin.\n\"The Mark licks its lips.\"",
    20 => "Hides you from enemies' eyes for a while.\n\"Their eyes. The Mark still stinks.\"",
    30 => "Explodes, dealing fire damage.\n\"For one breath, you have your own sun.\"",
    55 => "Burned remains of Jeanne. Still faintly warm.\n\"The Eclipse didn't get this one.\"",
  }

  def self.on?; TheEclipse.on?(:WORDS); end

  # "= line" and what follows it: { line => [lines] }
  def self.rewritten
    @rewritten ||= Hash[REWRITTEN.split(/^= /).drop(1).map { |part| key, *lines = part.strip.split("\n").map { |l| l.rstrip }; [key, lines] }]
  end

  # { name => [box, box, box] }
  def self.talk
    @talk ||= Hash[TALK.split(/^@ /).drop(1).map { |part| key, rest = part.split("\n", 2); [key.strip, rest.strip.split(/\n\n+/).map { |b| b.split("\n") }] }]
  end

  def self.boss_line(name)
    @bosses ||= Hash[BOSSES.split(/^@ /).drop(1).map { |part| key, *lines = part.strip.split("\n"); [key.strip, lines] }]
    @bosses[name] || OTHERS[rand(OTHERS.size)].split("\n")
  end

  # What's said instead of a message that starts with this line, or nil.
  def self.instead(line, map, event)
    line = line.to_s.rstrip
    rewritten["#{map}:#{event} #{line}"] || rewritten[line]
  end

  # One of the big messages. They're centered with wide spaces in front, so
  # those change with the length.
  def self.big(line)
    from, to = BIG.find { |k, _| line.include?(k) }
    return nil unless from
    more = (to.size - from.size) / 4
    pad  = line[/\A　*/].size
    line.sub(/\A　*/, "　" * [pad - more, 0].max).sub(from, to)
  end

  # The battle words are the game's own texts, so they're swapped in place
  # and put back when the mod is switched off.
  def self.apply
    want = on?
    return if want == @applied
    @own ||= Hash[BATTLE.keys.map { |k| [k, Vocab.const_get(k).dup] }]
    BATTLE.each { |k, text| Vocab.const_get(k).replace(want ? text : @own[k]) }
    @applied = want
  end
end
