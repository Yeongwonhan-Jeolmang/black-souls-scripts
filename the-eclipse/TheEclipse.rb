#==============================================================================
# ** The Eclipse                              BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Turns the whole game into a dark-fantasy nightmare in the spirit of
#    Berserk and the Souls games. The sun has been eaten. You carry a Mark that
#    draws the dead to you, a big piece of iron, and a rage that isn't
#    entirely yours. Enemies are far stronger, and you get new ways to
#    answer them.
#
#    FIGHTING
#    The ring      When something strikes at you, a ring closes in on it.
#                  WHITE is a blade: press Confirm as the ring closes and you
#                  deflect it. RED can't be stopped: press Cancel and you
#                  dodge it. The wrong key or the wrong moment hurts more
#                  than doing nothing.
#    Posture       Your hits and deflections wear an enemy down (the bar under
#                  it). When it breaks, it can't act and your next blow is
#                  a deathblow.
#    Taking back   Half of what a blow took can be won back by hitting something
#                  before long (the orange part of your HP).
#    Rage          Fills as you hit, deflect and get hit. Full, it's a command:
#                  twice the attack and speed, every swing hits all of them.
#                  But you can't steer it, it burns your HP, and close to death
#                  it takes over by itself. Later you decide what becomes of it.
#    The Offering  When you fall and a companion still stands, you can offer them
#                  to get back up. The Mark deepens, and they will remember.
#    No waiting    Enemies' gauges keep filling, slowly, while you choose.
#
#    ENEMIES
#    Eclipsed      Some normal enemies are dark red, much tougher, worth double.
#    Bosses        Every boss has a gift of its own (two, for many): it
#                  gets one at half HP and one more at its last fifth. There are 14,
#                  and each can be beaten once you know how.
#    Hunters       Four of them have your scent, and a fifth waits behind. They
#                  come during the Feast, leave when it goes badly, and come
#                  back as wounded as you left them.
#
#    THE WORLD
#    The sun       Goes dark as you win fights (a step every 2 wins, 5 steps).
#                  Each step makes enemies stronger and the world darker, but
#                  they carry more souls. A bonfire brings it back.
#    The Feast     While the sun is gone, the dead come for the Mark, out of
#                  nowhere, wherever there are enemies.
#    Healing       Weaker, and weaker again with every healing item in the same
#                  fight. A bonfire fills only half of your flasks.
#    Ailments      Hit you more often, and most of them last longer.
#    Hollowing     Each death takes 6% of your max HP, up to 30%. Picking up your
#                  lost souls or beating a boss gives it back.
#    Souls         Fewer, higher prices, and running from a fight costs a tenth.
#    The hunt      Enemies notice you from further away and run faster.
#
#    WHAT YOU FIND
#    Keepsakes     13 of them, from hunters, for what you've done, and
#                  in the world. You wear two. Each gives something and
#                  costs something. Change them near a bonfire.
#    Carved stones Somebody walked this road before you and left words on it.
#                  Stand on the red glow and press Confirm.
#    Bonfires      Your companions talk, about you and with each other. And there are
#                  the dreams, with the black dog in them.
#
#    THE MARK, in the main menu, has your keepsakes, what you know of the
#    hunters, the rules (every part can be switched off right there, and the
#    level changed) and a short guide.
#
#    Also: rewritten lines all over the story, new things to say for everybody,
#    a title and a name for every boss and place, colors that drain toward ink
#    and blood, a black sun over every fight, ash, eyes in the dark, a new
#    title screen, and lower music. The texts are at the bottom of this script.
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
  # SETTINGS (all but the first also under "The Mark" in the main menu;
  # what you change there is kept in that save and goes before these)
  #============================================================================

  ENABLED    = true     # false = this script does nothing

  # How hard: :partial (hard), :total (much harder: count on
  # having to be about twice as strong) or :black_sun (cruel)
  LEVEL      = :total

  # Each part can be switched off by itself.
  TIMING     = true     # the ring: deflect and dodge
  POSTURE    = true     # posture and deathblows
  REGAIN     = true     # hitting back wins back some of the HP you lost
  RAGE       = true     # the Rage command in battle
  OFFERING   = true     # offer a companion to get back up
  BOSSES     = true     # bosses' gifts, at half HP and near the end
  HUNTERS    = true     # the five who hunt you
  ECLIPSED   = true     # some enemies are Eclipsed
  NO_WAITING = true     # enemies' gauges fill while you choose
  SUN        = true     # winning fights makes the next ones harder until you rest
  FEAST      = true     # while the sun is gone, the dead attack you as you walk
  MARK       = true     # enemies go for you first; it glows when they're near
  KEEPSAKES  = true     # what the keepsakes you wear do
  STONES     = true     # carved stones on the ground
  HEALING    = true     # weaker healing, fewer flasks
  AILMENTS   = true     # ailments hit more often and last longer
  HUNT       = true     # enemies notice you from further away and are faster
  HOLLOWING  = true     # dying takes max HP
  SOULS      = true     # fewer souls, higher prices, running costs souls
  WORDS      = true     # the new dialogue, dreams, scenes at bonfires and texts
  DARKNESS   = true     # the dark around you on the map
  LOOK       = true     # colors, ash, lights, eyes, the black sun, windows, title
  BLOOD      = true     # slashes, spatter, and red edges when you're nearly dead
  MUSIC      = true     # lower music
  SAVE_AT_BONFIRES = false  # true = you can only save next to a bonfire

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  LEVELS = {
    #              enemies: HP, attack (bosses' own), defense, speed; then healing, flasks, gauge while choosing, souls, prices;
    #              and HP and attack on top of that as long as you can deflect and dodge
    :partial   => { :hp => 1.3, :boss_hp => 1.15, :atk => 1.15, :boss_atk => 1.05, :def => 1.0, :agi => 1.1,
                    :heal => 0.9, :flasks => 0.75, :clock => 0.04, :souls => 0.85, :price => 1.25, :eclipsed => 10, :timed_hp => 1.1, :timed_atk => 1.2 },
    :total     => { :hp => 1.6, :boss_hp => 1.35, :atk => 1.3, :boss_atk => 1.15, :def => 1.1, :agi => 1.2,
                    :heal => 0.75, :flasks => 0.5,  :clock => 0.12, :souls => 0.7,  :price => 1.5,  :eclipsed => 17, :timed_hp => 1.3, :timed_atk => 1.4 },
    :black_sun => { :hp => 2.2, :boss_hp => 1.7, :atk => 1.5, :boss_atk => 1.3, :def => 1.2, :agi => 1.35,
                    :heal => 0.6,  :flasks => 0.34, :clock => 0.22, :souls => 0.5,  :price => 2.0,  :eclipsed => 25, :timed_hp => 1.4, :timed_atk => 1.55 },
  }

  STEPS         = 5      # of the sun
  WINS_PER_STEP = 2
  STEP_POWER    = 0.05   # HP and attack for each step
  STEP_SOULS    = 0.10

  ECLIPSED_HP   = 1.6
  ECLIPSED_ATK  = 1.25
  DAWN          = 1.2    # a boss's attack, magic and speed after half HP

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
  RAGE_HIT    = 4        # what fills it: a hit, a kill, and all your HP lost once
  RAGE_KILL   = 10
  RAGE_HURT   = 80
  # What the beast in you is like: as it comes, chained, or let loose (the
  # dreams end in that choice). Turns, percent of max HP each turn costs, at
  # what part of your HP it takes over, and its strength on top.
  BEAST = [
    { :turns => 5, :burn => 5, :wakes => 0.25, :power => 1.0, :slow => true  },
    { :turns => 3, :burn => 0, :wakes => 0.0,  :power => 1.0, :slow => false },
    { :turns => 7, :burn => 8, :wakes => 0.4,  :power => 1.4, :slow => true  },
  ]

  FLASKS    = [1, 2]          # Herb Flask, Herb Flask M
  BONFIRES  = [1, 185, 189]   # common events
  DEATHS    = [11, 186, 188]
  RETRIEVAL = 32

  def self.opt(name)
    own = $game_system && $game_system.instance_variable_get(:@eclipse_options)
    own && own.key?(name) ? own[name] : const_get(name)
  end

  def self.set_opt(name, value)
    own = $game_system.instance_variable_get(:@eclipse_options) || {}
    own[name] = value
    $game_system.instance_variable_set(:@eclipse_options, own)
  end

  def self.on?(part = nil)
    opt(:ENABLED) && (part.nil? || opt(part))
  end

  def self.level(what)
    (LEVELS[opt(:LEVEL)] || LEVELS[:total])[what]
  end

  #--------------------------------------------------------------------------
  # * What is kept in your save
  #--------------------------------------------------------------------------
  def self.kept(key); $game_system.instance_variable_get(key).to_i; end
  def self.keep(key, n); $game_system.instance_variable_set(key, n); end

  # One more of something you've done; some of it earns you a keepsake.
  def self.count(key, n = 1)
    keep(key, kept(key) + n)
    EclipseKeepsakes.earned
  end

  def self.wins;   kept(:@eclipse_wins);   end
  def self.deaths; kept(:@eclipse_deaths); end

  def self.rage; kept(:@eclipse_rage); end
  def self.rage=(n)
    more = n.to_i - rage
    more = (more * 1.5).round if more > 0 && worn?(:collar)
    keep(:@eclipse_rage, [[rage + more, 0].max, 100].min)
  end

  def self.hero; $game_party && $game_party.members[0]; end
  def self.beast; BEAST[kept(:@eclipse_beast)] || BEAST[0]; end
  def self.worn?(id); EclipseKeepsakes.worn?(id); end

  # 0 = full sun, 5 = gone.
  def self.step
    return 0 unless on?(:SUN)
    n = wins / WINS_PER_STEP
    n -= 1 if n >= STEPS && worn?(:match) && wins < match_wins
    [n, STEPS].min
  end

  # The unlit match keeps the last light in for four more fights.
  def self.match_wins; STEPS * WINS_PER_STEP + 4; end

  def self.won(boss)
    before = step
    keep(:@eclipse_wins, [wins + 1, match_wins].min)
    count(:@eclipse_feasts) if before >= STEPS
    count(:@eclipse_bosses) if boss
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
    keep(:@eclipse_falls, kept(:@eclipse_falls) + 1)
    return unless on?(:HOLLOWING)
    keep(:@eclipse_deaths, [deaths + (worn?(:coin) ? 2 : 1), HOLLOW_MOST].min)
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
    (on?(:HOLLOWING) ? 1.0 - HOLLOW_STEP * deaths : 1.0)
  end

  #--------------------------------------------------------------------------
  # * Enemies
  #--------------------------------------------------------------------------
  def self.boss?(enemy)
    enemy.eclipse_hunter || enemy.collapse_type == 1 || enemy.state_rate(1) <= 0
  end

  def self.enemy_rate(param, enemy)
    sun  = 1.0 + STEP_POWER * step
    rate = case param
           when 0    then level(boss?(enemy) ? :boss_hp : :hp) * sun * (on?(:TIMING) ? level(:timed_hp) : 1) * (enemy.eclipsed? ? ECLIPSED_HP : 1)
           when 2, 4 then level(boss?(enemy) ? :boss_atk : :atk) * sun * (on?(:TIMING) ? level(:timed_atk) : 1) *
                          (enemy.eclipsed? ? ECLIPSED_ATK : 1) * (enemy.eclipse_dawn? ? DAWN : 1)
           when 3, 5 then level(:def)
           when 6    then level(:agi) * (enemy.eclipse_dawn? ? DAWN : 1)
           else 1.0
           end
    enemy.eclipse_hunter ? rate * EclipseHunters.rate(param, enemy.eclipse_hunter) : rate
  end

  def self.soul_rate(enemy)
    rate = (on?(:SOULS) ? level(:souls) : 1.0) * (1.0 + STEP_SOULS * step) * (enemy.eclipsed? ? 2 : 1)
    rate *= 1.3 if worn?(:coin)
    rate *= 2   if worn?(:invitation) && step >= STEPS
    rate *= 6   if enemy.eclipse_hunter
    rate
  end

  #--------------------------------------------------------------------------
  # * Healing, flasks, prices
  #--------------------------------------------------------------------------
  def self.heal_rate(times)
    level(:heal) * [HEAL_TIRED ** times, HEAL_LEAST].max
  end

  def self.flasks(full)
    n = on?(:HEALING) ? (full * level(:flasks)).ceil : full
    worn?(:match) && n > 1 ? n - 1 : n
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
    eclipse_gain_trait(eclipse_kit[2])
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
    return if EclipseHunters.arrive(@enemies)
    @enemies.each { |e| e.eclipse_gain_trait(e.eclipse_kit[1]) if TheEclipse.boss?(e) } if TheEclipse.on?(:BOSSES)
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
    hero.eclipse_rally_lost(lost) if equal?(hero) && user && user.enemy?
    if user.is_a?(Game_Enemy) && user.eclipse_trait?(:feast) && actor? && user.alive?
      user.hp += [lost, user.mhp * 3 / 100].min
    end
    if user.is_a?(Game_Enemy) && equal?(hero) && user.eclipse_trait?(:dread) && !hero.eclipse_answer
      hero.ap = 0 if hero.ap.to_f < ATB::MAX_AP && !hero.chanting?
    end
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

  # The hero, without asking for the members: they may be in the making.
  def eclipse_first?
    ids = $game_party && $game_party.instance_variable_get(:@actors)
    !!ids && ids[0] == @actor_id
  end

  alias eclipse_param_rate param_rate
  def param_rate(param_id)
    rate = eclipse_param_rate(param_id)
    return rate unless TheEclipse.on?
    rate *= TheEclipse.max_hp_rate if param_id == 0
    return rate unless eclipse_first?
    rate *= TheEclipse.beast[:power] if param_id == 2 && @eclipse_rage && $game_party.in_battle && state?(TheEclipse::RAGE_STATE)
    rate * EclipseKeepsakes.param_rate(param_id)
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
      rate *= EclipseKeepsakes.heal_rate if equal?(TheEclipse.hero)
      rate *= 0.5 if $game_party.in_battle && $game_troop.alive_members.any? { |e| e.eclipse_trait?(:rot) && !e.eclipse_broken? }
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
    add_debuff(6, 3) if $game_party.in_battle && alive? && TheEclipse.beast[:slow]
  end

  alias eclipse_state_rate state_rate
  def state_rate(state_id)
    rate = eclipse_state_rate(state_id)
    return rate unless TheEclipse::BAD.include?(state_id)
    rate *= TheEclipse::AILMENT_RATE if TheEclipse.on?(:AILMENTS)
    rate *= 0.5 if equal?(TheEclipse.hero) && TheEclipse.worn?(:wick)
    rate
  end

  alias eclipse_reset_state_counts reset_state_counts
  def reset_state_counts(state_id)
    eclipse_reset_state_counts(state_id)
    @state_turns[state_id] = TheEclipse.beast[:turns] if state_id == TheEclipse::RAGE_STATE && @eclipse_rage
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
    $game_party.members.each { |m| m.eclipse_heals = 0; m.eclipse_offered = m.eclipse_rage = m.eclipse_answer = m.eclipse_rally = m.eclipse_spared = nil }
    EclipseInk.clear
    EclipseDuel.clear
    boss = TheEclipse.on? ? $game_troop.members.find { |e| !e.hidden? && TheEclipse.boss?(e) } : nil
    scene = SceneManager.scene
    EclipseInk.card(boss.eclipse_kit[0], boss.name, 110) if boss
    eclipse_battle_start
    scene.eclipse_opening(boss) if boss && scene.is_a?(Scene_Battle)
  end

  alias eclipse_battle_end battle_end
  def battle_end(result)
    boss = result == 0 && $game_troop.members.any? { |e| TheEclipse.boss?(e) }
    TheEclipse.rage = 0 if TheEclipse.hero && TheEclipse.hero.eclipse_raging?
    $game_party.members.each { |m| m.appear; m.eclipse_offered = m.eclipse_rage = m.eclipse_rally = m.eclipse_answer = nil }
    EclipseHunters.over if TheEclipse.on?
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
    eclipse_after(who)
    if TheEclipse.on?(:BOSSES)
      $game_troop.alive_members.each do |e|
        eclipse_dawn(e) if e.eclipse_dawn_now?
        eclipse_last_stand(e) if e.eclipse_last_now?
      end
    end
    eclipse_hunter_leaves
    eclipse_offer
    eclipse_rage_wakes
  end

  def eclipse_say(text)
    @log_window.clear
    $game_message.background = 1
    $game_message.position = 1
    [text].flatten.each { |l| $game_message.add(l) }
    wait_for_message
  end

  # Someone in the fight. What's in 「」 is said in the game's own message box,
  # with their name, and their portrait if they have one; the rest is told.
  def eclipse_speak(lines, enemy)
    EclipseWords.spoken(lines).each do |said, box|
      next eclipse_say(box) unless said
      @log_window.clear
      $game_message.face_name = EclipseWords::FACES[enemy.enemy.name] || "" unless enemy.eclipse_hunter
      $game_temp.direct_show_name = enemy.name if $game_temp.respond_to?(:direct_show_name=)
      box.each { |l| $game_message.add(l) }
      wait_for_message
    end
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
    who.hp = [who.hp - who.mhp * TheEclipse.beast[:burn] / 100, 1].max
    refresh_status
  end

  # Full, and you're nearly dead: it doesn't ask.
  def eclipse_rage_wakes
    me = TheEclipse.hero
    return unless TheEclipse.on?(:RAGE) && TheEclipse.rage >= 100 && $game_troop.alive_members.any?
    return unless me && me.alive? && me.movable? && !me.eclipse_raging?
    return unless me.hp <= me.mhp * [TheEclipse.beast[:wakes], TheEclipse.worn?(:collar) ? 0.5 : 0].max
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
    return if TheEclipse.worn?(:thread)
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
    TheEclipse.count(:@eclipse_offerings)
    TheEclipse.keep(:@eclipse_gave, gift.id)
    eclipse_say(["#{gift.name} doesn't scream.", "You get up."])
  end

  def eclipse_dawn(enemy)
    enemy.eclipse_start_dawn
    $game_troop.screen.start_flash(Color.new(120, 0, 0, 200), 40)
    $game_troop.screen.start_shake(4, 5, 30)
    Audio.se_play("Audio/SE/Darkness3", 80, 70) rescue nil
    eclipse_speak(EclipseWords.boss_line(enemy), enemy) if TheEclipse.on?(:WORDS)
    EclipseInk.card("SHEDS ITS SHAPE", enemy.name)
    gift = enemy.eclipse_kit[2]
    eclipse_say(EclipseWords.trait(gift)) if gift && enemy.eclipse_trait?(gift)
    refresh_status
  end

  # A boss is announced, with what it is from the start.
  def eclipse_opening(boss)
    if boss.eclipse_hunter && TheEclipse.on?(:WORDS)
      eclipse_speak(EclipseHunters.greeting(boss.eclipse_hunter), boss)
    end
    first = (boss.eclipse_traits || [])[0]
    eclipse_say(EclipseWords.trait(first)) if first && boss.eclipse_trait?(first)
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
    if TheEclipse.on?(:HEALING) || TheEclipse.worn?(:match)
      full = $game_variables[@params[3]]
      extra = full - TheEclipse.flasks(full)
      $game_party.lose_item($data_items[@params[0]], extra) if extra > 0
    end
    return unless @params[0] == TheEclipse::FLASKS[0]
    night, fought = TheEclipse.step, TheEclipse.wins > 0
    TheEclipse.rested
    eclipse_camp(night) if fought && TheEclipse.on?(:WORDS)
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
    round = TheEclipse.kept(:@eclipse_talk_round)
    key   = EclipseWords.talk.key?(face) ? face : name
    boxes = EclipseWords.talk(round)[key] or return
    met = $game_system.instance_variable_get(:@eclipse_met) || {}
    light = TheEclipse.step >= TheEclipse::STEPS ? 2 : TheEclipse.step >= 2 ? 1 : 0
    now = [round, light]
    before = met[key]
    met[key] = now
    $game_system.instance_variable_set(:@eclipse_met, met)
    return if before.nil? || before == now
    eclipse_box(EclipseWords.news(key) || boxes[light], @params[2], face, index, name.empty? ? nil : name)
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
# ** EclipseDuel - answering an attack. A ring closes in on the enemy that
#    strikes at you: white is a blade (Confirm deflects it), red is something
#    you can't stop (Cancel dodges it).
#==============================================================================
module EclipseDuel
  PERFECT = 2        # frames off, at most
  WINDOW  = { :partial => 8, :total => 6, :black_sun => 4 }
  PACE    = { :partial => 50, :total => 44, :black_sun => 38 }
  # What an answer leaves of the damage.
  DAMAGE  = { :perfect => 0.0, :good => 0.3, :bad => 1.2 }

  BIG   = 116        # radius of the closing ring's picture; it closes at 34

  WHITE = [235, 232, 220]
  RED   = [225, 40, 30]

  class << self
    attr_reader :streak

    def clear; @streak = 0; end

    # Magic, and what hits everyone or can't miss, can only be dodged.
    def red?(enemy, item, targets)
      return true if enemy.eclipse_gaze || !item.physical? || targets.uniq.size > 1
      rand(100) < (enemy.eclipse_dawn? ? 25 : enemy.eclipsed? ? 15 : 0)
    end

    def window(enemy)
      n = WINDOW[TheEclipse.opt(:LEVEL)] || 6
      n += 2 if TheEclipse.worn?(:clapper)
      n -= [@streak.to_i, 3].min if enemy.eclipse_trait?(:mirror)
      [n, 2].max
    end

    # How long until it lands, and how long it hangs in the air halfway.
    # What has shed its shape stops keeping time.
    def pace(enemy)
      n = PACE[TheEclipse.opt(:LEVEL)] || 44
      return [n, 0] unless enemy.eclipse_dawn? || enemy.eclipsed?
      [[n * 3 / 4, 0], [n, 0], [n, 16], [n * 3 / 2, 0]][rand(4)]
    end

    # :perfect, :good, :bad (too early, or the wrong answer) or nil (none).
    def play(scene, enemy, red)
      teach(scene, red)
      hit, hang = pace(enemy)
      width = window(enemy)
      want  = red ? :B : :C
      color = red ? RED : WHITE
      still = Sprite.new
      ring  = Sprite.new
      still.bitmap = draw_ring(34, 5, color, 235)
      ring.bitmap  = draw_ring(BIG, 11, color, 255)      # drawn big and shown smaller: smooth
      [still, ring].each do |s|
        s.ox = s.oy = s.bitmap.width / 2
        s.x = [[enemy.screen_x, 70].max, Graphics.width - 70].min
        s.y = [[enemy.screen_y - 95, 90].max, 260].min
        s.z = EclipseInk::Z + 5
      end
      Audio.se_play("Audio/SE/#{red ? 'Bell1' : 'Key'}", red ? 70 : 75, red ? 70 : 130) rescue nil
      t, answer = 0, nil
      while t <= hit + width
        left = (hit - t) / hit.to_f                    # 1 at the start, 0 when it lands
        ring.zoom_x = ring.zoom_y = [1.0 + left * 2.4, 0.75].max * 34 / BIG
        ring.opacity = [120 + (1 - left) * 200, 255].min
        scene.update_basic
        key = [:C, :B].find { |k| Input.trigger?(k) }
        if key
          off = (t - hit).abs
          answer = key != want || off > width ? :bad : off <= PERFECT ? :perfect : :good
          break
        end
        if hang > 0 && t == hit / 2
          hang -= 1
        else
          t += 1
        end
      end
      answer
    ensure
      [still, ring].compact.each { |s| s.bitmap.dispose if s.bitmap; s.dispose }
    end

    def draw_ring(radius, thick, rgb, alpha)
      size = radius * 2 + 8
      b, c = Bitmap.new(size, size), size / 2
      [[radius + 2, 90], [radius, alpha]].each do |r, a|
        (-r...r).each { |y| h = Math.sqrt(r * r - y * y).to_i; b.fill_rect(c - h, c + y, h * 2, 1, Color.new(rgb[0], rgb[1], rgb[2], a)) if h > 0 }
      end
      r = radius - thick
      (-r...r).each { |y| h = Math.sqrt(r * r - y * y).to_i; b.fill_rect(c - h, c + y, h * 2, 1, Color.new(0, 0, 0, 0)) if h > 0 }
      b
    end

    # Once each, before the first one of its kind.
    def teach(scene, red)
      mark = red ? 2 : 1
      known = TheEclipse.kept(:@eclipse_taught)
      return if known & mark > 0
      TheEclipse.keep(:@eclipse_taught, known | mark)
      scene.eclipse_say(red ? EclipseWords::TEACH_RED : EclipseWords::TEACH_WHITE)
    end

    # What an answer does besides the damage.
    def settle(hero, enemy, answer)
      x, y = enemy.screen_x, [enemy.screen_y - 95, 90].max
      case answer
      when :perfect, :good
        dodged = hero.eclipse_answer_red
        @streak = @streak.to_i + 1
        TheEclipse.count(:@eclipse_answers)
        TheEclipse.rage += 5 if TheEclipse.on?(:RAGE)
        perfect = answer == :perfect
        if hero.ap.to_f < ATB::MAX_AP - 1 && !hero.chanting?       # not if you're about to act anyway
          hero.ap = [hero.ap.to_f + ATB::MAX_AP * (dodged && TheEclipse.worn?(:feather) ? 0.6 : perfect ? 0.25 : 0.1), ATB::MAX_AP - 1].min
        end
        unless dodged
          enemy.eclipse_hurt_posture(perfect ? 45 : 28)
          EclipseInk.sparks(x, y)
        end
        enemy.eclipse_veil_drops
        dodged ? Sound.play_evasion : (Audio.se_play("Audio/SE/Slash9", 85, perfect ? 150 : 120) rescue nil)
        EclipseInk.word(perfect ? (dodged ? "SLIPPED" : "PERFECT") : dodged ? "DODGED" : "DEFLECTED", x, y, perfect ? [255, 225, 130] : WHITE)
      when :bad
        @streak = 0
        Audio.se_play("Audio/SE/Break", 70, 90) rescue nil
        EclipseInk.word("GUARD BROKEN", x, y, RED)
      else
        @streak = 0
      end
    end
  end
end

class Game_Actor < Game_Battler
  attr_accessor :eclipse_answer, :eclipse_answer_red, :eclipse_rally

  alias eclipse_answer_item_apply item_apply
  def item_apply(user, item)
    if @eclipse_answer && user && user.enemy? && @eclipse_answer_red && [:perfect, :good].include?(@eclipse_answer)
      @result.clear
      @result.used = @result.evaded = true
      return
    end
    eclipse_answer_item_apply(user, item)
  end

  alias eclipse_answer_make_damage make_damage_value
  def make_damage_value(user, item)
    eclipse_answer_make_damage(user, item)
    return unless user && user.enemy? && @result.hp_damage > 0
    rate = 1.0
    if @eclipse_answer
      rate = EclipseDuel::DAMAGE[@eclipse_answer] || 1.0
      rate = 1.6 if @eclipse_answer == :bad && TheEclipse.worn?(:clapper)
    end
    rate *= 1.7 if user.eclipse_gaze
    rate *= 1.15 if equal?(TheEclipse.hero) && TheEclipse.worn?(:splinter)
    rate *= 1.15 if user.eclipse_last?
    rate *= 1 + 0.08 * user.eclipse_count.to_i if user.eclipse_trait?(:frenzy)
    @result.hp_damage = (@result.hp_damage * rate).to_i
    @result.hp_drain  = (@result.hp_drain * rate).to_i
    # Sir Nobody's gorget: once a fight you're left standing.
    if @result.hp_damage >= hp && equal?(TheEclipse.hero) && TheEclipse.worn?(:gorget) && !@eclipse_spared && hp > 1
      @eclipse_spared = true
      @result.hp_damage = hp - 1
      EclipseInk.word("NOT YET", Graphics.width / 2, 200, [255, 225, 130])
    end
  end
  attr_writer :eclipse_spared

  alias eclipse_answer_add_state item_effect_add_state
  def item_effect_add_state(user, item, effect)
    return if user && user.enemy? && [:perfect, :good].include?(@eclipse_answer)
    eclipse_answer_add_state(user, item, effect)
  end

  #--------------------------------------------------------------------------
  # * Half of what a blow took can be taken back, while you're hitting
  #--------------------------------------------------------------------------
  def eclipse_rally_lost(lost)
    return unless TheEclipse.on?(:REGAIN) && equal?(TheEclipse.hero) && alive?
    @eclipse_rally = [@eclipse_rally.to_i + lost / 2, mhp * 35 / 100].min
  end

  def eclipse_rally_back(dealt)
    return unless @eclipse_rally.to_i > 0 && alive?
    n = TheEclipse.worn?(:nail) ? @eclipse_rally : [@eclipse_rally, [dealt / 4, mhp * 4 / 100].max].min
    @eclipse_rally -= n
    self.hp += n
  end
end

class Window_Base < Window
  # The part of your HP that can still be taken back.
  alias eclipse_draw_actor_hp draw_actor_hp
  def draw_actor_hp(actor, x, y, width = 124)
    eclipse_draw_actor_hp(actor, x, y, width)
    return unless $game_party.in_battle && actor.eclipse_rally.to_i > 0
    from = (width * actor.hp_rate).to_i
    long = [(width * actor.eclipse_rally / actor.mhp.to_f).to_i, width - from].min
    contents.fill_rect(x + from, y + line_height - 8, long, 6, Color.new(235, 120, 40, 200)) if long > 0
  end
end

#==============================================================================
# ** Posture: hits and deflections wear an enemy down until it breaks. Then it
#    can't act, and your next blow is a deathblow.
#==============================================================================
class Game_Enemy < Game_Battler
  attr_accessor :eclipse_using, :eclipse_gaze, :eclipse_count, :eclipse_deathblow, :eclipse_held
  attr_accessor :eclipse_hunter
  attr_reader   :eclipse_posture, :eclipse_traits

  BROKEN_ACTIONS = 3        # of your side, and it's back
  BROKEN_TICKS   = 160      # or after this long, if nobody can act

  # Gifts that only make sense with the part that beats them.
  NEEDS = { :shell => :POSTURE, :veil => :TIMING, :gaze => :TIMING, :mirror => :TIMING }

  def eclipse_trait?(t)
    !!@eclipse_traits && @eclipse_traits.include?(t) && TheEclipse.on?(:BOSSES) && (!NEEDS[t] || TheEclipse.on?(NEEDS[t]))
  end

  def eclipse_last?;    !!@eclipse_last;            end
  def eclipse_broken?;  @eclipse_broken.to_i > 0;   end
  def eclipse_posture_rate; eclipse_broken? ? 1.0 : [@eclipse_posture.to_f / 100, 1.0].min; end

  def eclipse_hurt_posture(n)
    return unless TheEclipse.on?(:POSTURE) && alive? && !eclipse_broken?
    n *= 0.5 if TheEclipse.boss?(self)
    n *= 1.3 if TheEclipse.worn?(:eyelid)
    n *= 0.8 if TheEclipse.worn?(:thumb)
    @eclipse_posture = @eclipse_posture.to_f + n
    eclipse_break if @eclipse_posture >= 100
  end

  def eclipse_break
    @eclipse_posture = 100
    @eclipse_broken  = BROKEN_ACTIONS
    @eclipse_ticks   = BROKEN_TICKS
    clear_chant if chanting?
    @ap = 0
    @eclipse_count = 0
    @eclipse_gaze  = false
    @eclipse_shell_gone = true
    eclipse_let_go
    TheEclipse.count(:@eclipse_breaks)
    Audio.se_play("Audio/SE/Break", 95, 70) rescue nil
    EclipseInk.word("BROKEN", screen_x, [screen_y - 70, 110].max, [255, 190, 60])
  end

  def eclipse_mend
    @eclipse_broken = @eclipse_posture = 0
  end

  # After somebody on your side has acted.
  def eclipse_recover
    return unless eclipse_broken?
    @eclipse_broken -= 1
    eclipse_mend if @eclipse_broken <= 0
  end

  # It finds its feet again as it acts.
  def eclipse_steady
    @eclipse_posture = [@eclipse_posture.to_f - 8, 0].max unless eclipse_broken?
  end

  def eclipse_veil_drops
    @eclipse_veil = 3 if eclipse_trait?(:veil)      # of its turns without it
  end

  # Whoever it swallowed.
  def eclipse_let_go
    return unless @eclipse_held
    @eclipse_held.appear
    EclipseInk.word("#{@eclipse_held.name} is free", Graphics.width / 2, 210, EclipseDuel::WHITE)
    @eclipse_held = nil
  end

  alias eclipse_gain_point ap_gain_point
  def ap_gain_point
    n = eclipse_gain_point
    return n unless eclipse_broken?
    @eclipse_ticks = @eclipse_ticks.to_i - 1
    eclipse_mend if @eclipse_ticks <= 0
    0
  end

  # What shows as the enemy uses it; the ring comes before the animation.
  alias eclipse_use_item use_item
  def use_item(item)
    @eclipse_using = item
    eclipse_use_item(item)
  end

  alias eclipse_item_eva item_eva
  def item_eva(user, item)
    rate = eclipse_item_eva(user, item)
    eclipse_trait?(:veil) && @eclipse_veil.to_i <= 0 && !eclipse_broken? && user && user.actor? ? [rate, 0.5].max : rate
  end

  alias eclipse_state_rate state_rate
  def state_rate(state_id)
    return eclipse_state_rate(state_id) unless @eclipse_hunter
    state_id == 1 ? 0 : eclipse_state_rate(state_id) * 0.4
  end

  alias eclipse_make_damage make_damage_value
  def make_damage_value(user, item)
    eclipse_make_damage(user, item)
    @eclipse_deathblow = false
    return unless user && user.actor? && @result.hp_damage > 0
    rate = 1.0
    rate *= 1.25 if user.equal?(TheEclipse.hero) && TheEclipse.worn?(:splinter)
    if eclipse_broken?
      if user.equal?(TheEclipse.hero)
        @eclipse_deathblow = true
        rate *= TheEclipse.boss?(self) ? 2.2 : 3.0
        rate /= 1.5 if @result.critical        # it's a critical hit as it is
        @result.critical = true
      else
        rate *= 1.3
      end
    elsif eclipse_trait?(:shell) && !@eclipse_shell_gone
      rate *= 0.35
    end
    n = (@result.hp_damage * rate).to_i
    n = [n, hp - 1].min if @eclipse_hunter && EclipseHunters.leaves_at(@eclipse_hunter) > 0
    @result.hp_damage = [n, 0].max
  end

  alias eclipse_posture_execute execute_damage
  def execute_damage(user)
    before = hp
    eclipse_posture_execute(user)
    lost = before - hp
    return if lost <= 0 || !user || !user.actor?
    if @eclipse_deathblow
      @eclipse_deathblow = false
      eclipse_mend
      TheEclipse.count(:@eclipse_deathblows)
      EclipseInk.deathblow(self)
      user.hp += user.mhp * 15 / 100 if TheEclipse.worn?(:thumb)
    elsif !eclipse_broken?
      n = user.equal?(TheEclipse.hero) ? 14 : 8
      n *= 1.6 if @result.critical
      n *= 1.5 if user.eclipse_raging?
      eclipse_hurt_posture(n)
    end
    user.eclipse_rally_back(lost) if user.equal?(TheEclipse.hero)
    if eclipse_trait?(:thorns) && !eclipse_broken?
      user.hp = [user.hp - [lost * 12 / 100, user.mhp * 8 / 100].min, 1].max
    end
  end

  #--------------------------------------------------------------------------
  # * What a boss is, from its first breath to its last
  #--------------------------------------------------------------------------
  def eclipse_kit
    @eclipse_hunter ? EclipseHunters::ALL[@eclipse_hunter][:kit] : EclipseWords.kit(enemy.name)
  end

  def eclipse_gain_trait(t)
    return unless t
    @eclipse_traits ||= []
    @eclipse_traits << t unless @eclipse_traits.include?(t)
    @eclipse_count = 0
    @eclipse_shell_gone = false if t == :shell
  end

  def eclipse_last_now?
    @eclipse_dawn && !@eclipse_last && alive? && !hidden? && hp > 1 && hp * 5 <= mhp && TheEclipse.boss?(self)
  end

  def eclipse_start_last
    @eclipse_last = true
    eclipse_gain_trait(eclipse_kit[3])
    if eclipse_trait?(:grave) && !@eclipse_rose
      @eclipse_rose = true
      self.hp = mhp * 35 / 100
    end
    @eclipse_shell_gone = false if eclipse_trait?(:shell)
    @ap = [@ap.to_i, ATB::MAX_AP * 7 / 10].max unless chanting?
  end
end

class Scene_Battle < Scene_Base
  #--------------------------------------------------------------------------
  # * An enemy strikes: the ring, if it's at you and you can answer
  #--------------------------------------------------------------------------
  alias eclipse_show_animation show_animation
  def show_animation(targets, animation_id)
    eclipse_answer(targets.compact)
    eclipse_show_animation(targets, animation_id)
  end

  def eclipse_answer(targets)
    enemy = @subject
    return unless enemy.is_a?(Game_Enemy) && enemy.eclipse_using
    item, enemy.eclipse_using = enemy.eclipse_using, nil
    me = TheEclipse.hero
    me.eclipse_answer = nil if me
    return unless me && TheEclipse.on?(:TIMING) && item.for_opponent? && targets.include?(me)
    return if me.dead? || !me.movable? || me.confusion? || me.eclipse_raging?
    red = EclipseDuel.red?(enemy, item, targets)
    me.eclipse_answer_red = red
    me.eclipse_answer = EclipseDuel.play(self, enemy, red)
    EclipseDuel.settle(me, enemy, me.eclipse_answer)
    refresh_status
  end

  #--------------------------------------------------------------------------
  # * After every action: what it leaves behind
  #--------------------------------------------------------------------------
  def eclipse_after(who)
    me = TheEclipse.hero
    me.eclipse_answer = nil if me
    if who && who.actor?
      $game_troop.members.each { |e| e.eclipse_recover }
      me.eclipse_rally = me.eclipse_rally.to_i / 2 if who.equal?(me)
    elsif who.is_a?(Game_Enemy) && who.alive? && !who.hidden?
      who.eclipse_steady
      eclipse_trait_turn(who) if TheEclipse.on?(:BOSSES)
    end
    refresh_status
  end

  def eclipse_hurt_all(percent, word, color)
    $game_party.alive_members.each { |m| m.hp = [m.hp - m.mhp * percent / 100, 1].max }
    EclipseInk.word(word, Graphics.width / 2, 200, color)
    refresh_status
  end

  #--------------------------------------------------------------------------
  # * What a boss's gifts do at the end of its turn
  #--------------------------------------------------------------------------
  def eclipse_trait_turn(e)
    return if e.eclipse_broken? || !e.eclipse_traits
    gazed = e.eclipse_gaze
    e.eclipse_gaze = false
    n = e.eclipse_count = e.eclipse_count.to_i + 1
    n = e.eclipse_count = 5 if e.eclipse_trait?(:frenzy) && n > 5
    e.eclipse_veil_turn
    if e.eclipse_trait?(:dirge)
      if n % 4 == 0
        $game_troop.screen.start_flash(Color.new(230, 220, 200, 230), 50)
        Audio.se_play("Audio/SE/Bell2", 100, 50) rescue nil
        eclipse_hurt_all(45, "THE LAST TOLL", EclipseDuel::RED)
      else
        Audio.se_play("Audio/SE/Bell2", 80, 60 + n % 4 * 10) rescue nil
        EclipseInk.word("TOLL #{n % 4} OF 3", e.screen_x, 120, [230, 210, 170])
      end
    end
    if e.eclipse_trait?(:ember)
      Audio.se_play("Audio/SE/Fire1", 60, 70) rescue nil
      eclipse_hurt_all(4, "EVERYTHING BURNS", [255, 130, 50])
    end
    if e.eclipse_trait?(:gaze) && !gazed && n % 2 == 0
      e.eclipse_gaze = true
      EclipseInk.word("IT SEES YOU", e.screen_x, 120, EclipseDuel::RED)
    end
    eclipse_swallow(e) if e.eclipse_trait?(:devour) && !e.eclipse_held && n % 3 == 0
    e.ap = [e.ap.to_f, ATB::MAX_AP * 0.5].max if e.eclipse_trait?(:relentless)
  end

  def eclipse_swallow(e)
    prey = $game_party.alive_members.reject { |m| m.equal?(TheEclipse.hero) }
    if prey.empty?
      eclipse_hurt_all(15, "IT TAKES A BITE", EclipseDuel::RED)
      e.hp += e.mhp * 3 / 100
      return
    end
    e.eclipse_held = prey[rand(prey.size)]
    e.eclipse_held.hide
    Audio.se_play("Audio/SE/Bite", 100, 60) rescue nil
    EclipseInk.word("#{e.eclipse_held.name} IS SWALLOWED", Graphics.width / 2, 200, EclipseDuel::RED)
  end

  #--------------------------------------------------------------------------
  # * A fifth of its HP left
  #--------------------------------------------------------------------------
  def eclipse_last_stand(e)
    before = (e.eclipse_traits || []).dup
    e.eclipse_start_last
    $game_troop.screen.start_flash(Color.new(200, 0, 0, 220), 50)
    $game_troop.screen.start_shake(5, 5, 40)
    Audio.se_play("Audio/SE/Monster4", 95, 60) rescue nil
    EclipseInk.card("LAST STAND", e.name)
    new = (e.eclipse_traits || []) - before
    eclipse_say(EclipseWords.trait(new[0])) if new[0] && e.eclipse_trait?(new[0])
    refresh_status
  end
end

class Game_Enemy < Game_Battler
  def eclipse_veil_turn
    @eclipse_veil = @eclipse_veil.to_i - 1 if @eclipse_veil.to_i > 0
  end
end

#==============================================================================
# ** The posture bar over an enemy
#==============================================================================
class Sprite_EclipsePosture < Sprite
  WIDTH = 70

  def initialize(viewport, battler)
    super(viewport)
    @battler = battler
    self.bitmap = Bitmap.new(WIDTH, 7)
    self.ox = WIDTH / 2
    self.z = 400
    self.visible = false
  end

  def update
    super
    show = TheEclipse.on?(:POSTURE) && @battler.alive? && !@battler.hidden? && (@battler.eclipse_posture.to_f > 0 || @battler.eclipse_broken?)
    self.visible = show
    return unless show
    self.x = @battler.screen_x
    self.y = @battler.screen_y + 12
    @beat = @beat.to_i + 1
    self.opacity = @battler.eclipse_broken? ? 130 + (Math.sin(@beat * 0.25) * 120).to_i.abs : 255
    long = ((WIDTH - 2) * @battler.eclipse_posture_rate).to_i
    return if long == @long && @was_broken == @battler.eclipse_broken?
    @long, @was_broken = long, @battler.eclipse_broken?
    bitmap.fill_rect(0, 0, WIDTH, 7, Color.new(10, 4, 8, 210))
    color = @was_broken ? Color.new(255, 50, 35) : Color.new(232, 228, 214)
    bitmap.fill_rect(WIDTH / 2 - long / 2, 2, long, 3, color) if long > 0      # from the middle outward
  end

  def dispose
    bitmap.dispose if bitmap && !bitmap.disposed?
    super
  end
end

class Spriteset_Battle
  alias eclipse_create_enemies create_enemies
  def create_enemies
    eclipse_create_enemies
    @eclipse_posture = $game_troop.members.map { |e| Sprite_EclipsePosture.new(@viewport1, e) }
  end

  alias eclipse_update_enemies update_enemies
  def update_enemies
    eclipse_update_enemies
    @eclipse_posture.each { |s| s.update } if @eclipse_posture
  end

  alias eclipse_dispose_enemies dispose_enemies
  def dispose_enemies
    eclipse_dispose_enemies
    @eclipse_posture.each { |s| s.dispose } if @eclipse_posture
    @eclipse_posture = nil
  end
end

#==============================================================================
# ** EclipseHunters - five who have your scent. They come during the Feast,
#    with the strength of whatever lives where they find you, leave when it
#    goes badly, and come back as wounded as you left them.
#==============================================================================
module EclipseHunters
  CHANCE = 30        # of 100 attacks during the Feast
  LEAVES = [0.6, 0.25]   # with this much HP left, the first time and the second

  # :picture is one of the game's own enemies' (the first that exists).
  # :kit is what a boss has: title, and gifts at the start, half HP, a fifth.
  ALL = {
    :knight => { :name => "Sir Nobody",      :kit => ["who sold his name to keep his armor", nil, :shell, :relentless],
                 :picture => ["78", "79"],       :hp => 5.0, :atk => 1.2,  :agi => 0.9, :gift => :gorget },
    :nun    => { :name => "The Candle Nun",  :kit => ["who burns so that others may be seen", :ember, :rot, nil],
                 :picture => ["79", "78"],       :hp => 4.0, :atk => 1.1,  :agi => 1.0, :gift => :wick },
    :hound  => { :name => "The Grey Hound",  :kit => ["who was let off the chain once", nil, :frenzy, :feast],
                 :picture => ["Werewolf", "78"], :hp => 3.8, :atk => 1.1,  :agi => 1.4, :gift => :collar },
    :ringer => { :name => "The Bellringer",  :kit => ["who has counted everyone but you", nil, :dirge, :veil],
                 :picture => ["41", "40"],       :hp => 4.4, :atk => 1.15, :agi => 1.0, :gift => :clapper },
    :guest  => { :name => "The Guest of Honour", :kit => ["whose chair you've been keeping warm", :mirror, :gaze, :grave],
                 :picture => ["40", "41"],       :hp => 6.5, :atk => 1.35, :agi => 1.2, :gift => :invitation },
  }
  LAST = :guest      # only comes when the other four are dead

  class << self
    # { id => [times met, part of its HP left, dead] }
    def log
      $game_system.instance_variable_get(:@eclipse_hunters) || $game_system.instance_variable_set(:@eclipse_hunters, {})
    end

    def entry(id); log[id] ||= [0, 1.0, false]; end
    def dead?(id); !!log[id] && log[id][2]; end
    def met?(id);  !!log[id] && log[id][0] > 0; end
    def slain;     ALL.keys.select { |id| dead?(id) }; end

    def around
      left = ALL.keys.reject { |id| dead?(id) }
      left.size > 1 ? left - [LAST] : left
    end

    def rate(param, id)
      h = ALL[id]
      case param
      when 0    then h[:hp]
      when 2, 4 then h[:atk]
      when 6    then h[:agi]
      else 1.0
      end
    end

    # How much HP it leaves with, this time. 0 = it stays until one of you falls.
    def leaves_at(id)
      id == LAST ? 0 : LEAVES[entry(id)[0] - 1] || 0
    end

    # The next fight is one of them.
    def call_one(id = nil)
      @next = id || around[rand(around.size)]
    end

    def coming; @next; end

    def comes?
      TheEclipse.on?(:HUNTERS) && around.any? && rand(100) < CHANCE
    end

    # Takes the place of the strongest one of a troop that was just set up.
    def arrive(enemies)
      id, @next = @next, nil
      @here = nil
      return false unless id && TheEclipse.on?(:HUNTERS) && enemies.any?
      host = enemies.max_by { |e| e.mhp * [e.atk, e.mat].max }
      enemies.each { |e| e.hide unless e.equal?(host) }
      enemies.delete_if { |e| !e.equal?(host) }
      entry(id)[0] += 1
      host.eclipse_become_hunter(id, entry(id)[1])
      @here = host
      true
    end

    def picture(id)
      have = $data_enemies.compact.map { |e| e.battler_name }
      ALL[id][:picture].find { |n| have.include?(n) } || $data_enemies[1].battler_name
    end

    # After the fight, however it went.
    def over
      e, @here = @here, nil
      return unless e
      id = e.eclipse_hunter
      if e.dead?
        entry(id)[1], entry(id)[2] = 0.0, true
        TheEclipse.keep(:@eclipse_last_slain, ALL.keys.index(id) + 1)
        TheEclipse.tell(EclipseWords.hunter(id)[6]) if TheEclipse.on?(:WORDS)
        EclipseKeepsakes.give(ALL[id][:gift])
      else
        entry(id)[1] = [e.hp_rate, 0.02].max
      end
    end

    def greeting(id)
      lines = EclipseWords.hunter(id)
      lines[[entry(id)[0], 3].min - 1] || lines[0]
    end

    def parting(id)
      EclipseWords.hunter(id)[entry(id)[0] >= 2 ? 4 : 3]
    end

  end
end

class Game_Enemy < Game_Battler
  def eclipse_become_hunter(id, part)
    @eclipse_hunter = id
    @index          = 0
    @original_name  = EclipseHunters::ALL[id][:name]
    @letter, @plural = "", false
    @battler_name   = EclipseHunters.picture(id)
    @battler_hue    = 0
    @screen_x, @screen_y = Graphics.width / 2, 300
    eclipse_gain_trait(eclipse_kit[1])
    @hp = [(mhp * part).to_i, 1].max
    # What it was at when it left, it still is.
    @eclipse_dawn = true if part <= 0.5
    eclipse_gain_trait(eclipse_kit[2]) if part <= 0.5
  end
end

class Game_Enemy < Game_Battler
  alias eclipse_collapse_type collapse_type
  def collapse_type
    @eclipse_hunter ? 1 : eclipse_collapse_type
  end
end

class Scene_Battle < Scene_Base
  # A hunter that has had enough for now.
  def eclipse_hunter_leaves
    e = $game_troop.alive_members.find { |x| x.eclipse_hunter } or return
    id = e.eclipse_hunter
    return if EclipseHunters.leaves_at(id) == 0 || e.hp_rate > EclipseHunters.leaves_at(id) || $game_party.all_dead?
    eclipse_speak(EclipseHunters.parting(id), e) if TheEclipse.on?(:WORDS)
    EclipseInk.word("#{e.name} IS GONE", Graphics.width / 2, 200, EclipseDuel::WHITE)
    e.escape
    BattleManager.judge_win_loss
  end
end

#==============================================================================
# ** EclipseKeepsakes - what you took from others, or were given. Each gives
#    something and costs something. You wear two (three once all five hunters
#    are dead), and change them near a bonfire.
#==============================================================================
module EclipseKeepsakes
  # :deed is what earns it: a count kept in your save, and how much of it.
  # The others come from the hunters. The texts are in EclipseWords.
  ALL = [
    [:splinter,   :@eclipse_bosses,     1],
    [:thumb,      :@eclipse_deathblows, 20],
    [:eyelid,     :@eclipse_answers,    60],
    [:match,      :@eclipse_feasts,     5],
    [:thread,     :@eclipse_camps,      5],
    [:feather,    :@eclipse_stones,     5],
    [:nail,       :@eclipse_stones,     15],
    [:coin,       :@eclipse_stones,     28],
    [:gorget,     nil, :knight],
    [:wick,       nil, :nun],
    [:collar,     nil, :hound],
    [:clapper,    nil, :ringer],
    [:invitation, nil, :guest],
  ]

  class << self
    def ids; ALL.map { |k| k[0] }; end

    def list(key)
      $game_system.instance_variable_get(key) || $game_system.instance_variable_set(key, [])
    end

    def owned; list(:@eclipse_keepsakes); end
    def worn;  list(:@eclipse_worn);      end

    def worn?(id)
      $game_system && TheEclipse.on?(:KEEPSAKES) && worn.include?(id)
    end

    def slots; EclipseHunters.dead?(EclipseHunters::LAST) ? 3 : 2; end

    def give(id)
      return if owned.include?(id)
      owned << id
      worn << id if worn.size < slots       # the first ones go straight on
      name, = EclipseWords.keepsake(id)
      TheEclipse.tell(["You keep \\C[10]#{name}\\C[0].", worn.include?(id) ? "You wear it now. More under The Mark, in the menu." : "Wear it near a bonfire: The Mark, in the menu."])
    end

    # Has what you've done earned you one?
    def earned
      return unless TheEclipse.on?(:KEEPSAKES)
      ALL.each { |id, deed, n| give(id) if deed && !owned.include?(id) && TheEclipse.kept(deed) >= n }
    end

    # :on, :off, or why not (:far, :full)
    def toggle(id)
      return :far unless TheEclipse.by_bonfire?
      return worn.delete(id) && :off if worn.include?(id)
      return :full if worn.size >= slots
      worn << id
      :on
    end

    #------------------------------------------------------------------------
    # * What they do to your stats: 0 max HP, 2 attack, 3 defense, 4 magic, 5 spirit, 6 speed
    #------------------------------------------------------------------------
    def param_rate(param)
      rate = 1.0
      rate *= 0.9  if param == 0 && worn?(:feather)
      rate *= 0.9  if (param == 3 || param == 5) && worn?(:eyelid)
      if param >= 2 && param <= 5 && worn?(:thread)
        rate *= 1 + 0.06 * $game_party.members.count { |m| m.alive? && !m.hidden? && !m.equal?(TheEclipse.hero) }
      end
      rate
    end

    def heal_rate
      (worn?(:gorget) ? 0.75 : 1.0) * (worn?(:nail) ? 0.7 : 1.0)
    end
  end
end

#==============================================================================
# ** Things you're told once you're back on the map and nothing is going on
#==============================================================================
module TheEclipse
  def self.tell(*boxes)
    @told = [] if @told_in != $game_system.object_id     # another save was loaded
    @told_in = $game_system.object_id
    @told.concat(boxes.compact)
  end

  def self.telling?
    !!@told && @told.any? && @told_in == $game_system.object_id
  end

  def self.free?
    !$game_map.interpreter.running? && !$game_message.busy? && !$game_player.transfer? && !$game_player.moving?
  end

  def self.tell_now
    return unless telling? && free?
    boxes, @told = @told, []
    run_boxes(boxes, "Chest")
  end

  # An event that only says something, on a dimmed screen.
  def self.run_boxes(boxes, sound = nil)
    list = sound ? [[250, 0, RPG::SE.new(sound, 70, 60)]] : []
    boxes.each { |box| list << [101, 0, "", 0, 1, 1]; box.each { |l| list << [401, 0, l] } }
    list << [0, 0]
    $game_map.interpreter.setup(list.map { |code, indent, *params| RPG::EventCommand.new(code, indent, params) })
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
    @feast_left ||= (FEAST_STEPS / 2 + rand(FEAST_STEPS)) / (worn?(:invitation) ? 2 : 1)
    @feast_left -= 1
    return if @feast_left > 0 || feast_troops.empty?
    @feast_left = nil
    hunter = EclipseHunters.comes? ? EclipseHunters.call_one : nil
    troop  = hunter ? feast_troops.max_by { |id| troop_power(id) } : feast_troops[rand(feast_troops.size)]
    $game_map.interpreter.setup(feast_list(troop, hunter))
  end

  # A hunter is as strong as the strongest thing that lives here.
  def self.troop_power(id)
    $data_troops[id].members.map { |m| e = $data_enemies[m.enemy_id]; e.params[0] * [e.params[2], e.params[4]].max }.max || 0
  end

  # The same commands a map enemy has: a fight, and the game's own death.
  def self.feast_list(troop, hunter = nil)
    lines = hunter ? EclipseWords.hunter_near(hunter) : EclipseWords::FEAST[rand(EclipseWords::FEAST.size)]
    list = [[250, 0, RPG::SE.new("Darkness3", 90, 60)], [224, 0, Color.new(120, 0, 0, 200), 30, false],
            [101, 0, "", 0, 1, 1]] + lines.map { |l| [401, 0, l] } +
           [[301, 0, 0, troop, true, true], [601, 0], [0, 1], [602, 0], [0, 1], [603, 0], [117, 1, DEATHS[0]], [0, 1], [604, 0], [0, 0]]
    list.map { |code, indent, *params| RPG::EventCommand.new(code, indent, params) }
  end

  # Shown once, the first time you're free to walk with this switched on.
  def self.intro
    return if kept(:@eclipse_intro) > 0 || !EclipseWords.on?
    return unless free?
    keep(:@eclipse_intro, 1)
    run_boxes(EclipseWords::INTRO, "Darkness3")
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
    return n unless @reaction_distance > 0
    n += 2 if TheEclipse.on?(:HUNT)
    n += 2 if TheEclipse.worn?(:wick)
    n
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
# ** At a bonfire: a dream if the sun was nearly gone, or your companions talk
#==============================================================================
class Game_Interpreter
  def eclipse_camp(night)
    gave = $game_actors[TheEclipse.kept(:@eclipse_gave)] if TheEclipse.kept(:@eclipse_gave) > 0
    TheEclipse.keep(:@eclipse_gave, 0)
    if gave && $game_party.members.include?(gave)
      return eclipse_scene(EclipseWords.offered(gave.face_name), gave.face_name)
    end
    dream = TheEclipse.kept(:@eclipse_dreams)
    if night >= 3 && dream < EclipseWords::DREAMS.size
      TheEclipse.keep(:@eclipse_dreams, dream + 1)
      eclipse_box(EclipseWords::DREAMS[dream], 1)
      eclipse_beast if dream + 1 == EclipseWords::DREAMS.size
      return
    end
    here = $game_party.members.drop(1).map { |m| m.face_name }
    seen = $game_system.instance_variable_get(:@eclipse_scenes) || []
    left = EclipseWords.camps.keys.reject { |k| seen.include?(k) || (k.split(/[+#]/).reject { |x| x =~ /\A\d*\z/ } - here).any? }
    key  = left.find { |k| k.include?("+") } || left[0]
    return unless key
    $game_system.instance_variable_set(:@eclipse_scenes, seen + [key])
    eclipse_scene(EclipseWords.camps[key], key[/\A[^+#]+/])
    TheEclipse.count(:@eclipse_camps)
  end

  # [[face or nil, lines]]; whoever has no face of their own is the first one.
  def eclipse_scene(boxes, first)
    boxes.each do |face, lines|
      face ||= first
      who = face == "-" ? nil : $game_party.members.find { |m| m.face_name == face }
      who ? eclipse_box(lines, 0, who.face_name, who.face_index, who.name) : eclipse_box(lines, 1)
    end
  end

  # The last dream: what becomes of the dog.
  def eclipse_beast
    picked = 0
    $game_message.background, $game_message.position = 1, 1
    EclipseWords::DOG_ASKS.each { |l| $game_message.add(l) }
    EclipseWords::DOG_ANSWERS.each { |l| $game_message.choices.push(l) }
    $game_message.choice_cancel_type = 0
    $game_message.choice_proc = Proc.new { |n| picked = n }
    wait_for_message
    TheEclipse.keep(:@eclipse_beast, picked == 0 ? 1 : 2)
    EclipseWords::DOG_AFTER[picked == 0 ? 0 : 1].each { |box| eclipse_box(box, 1) }
  end
end

#==============================================================================
# ** EclipseStones - words somebody left on the ground
#==============================================================================
module EclipseStones
  FAR  = 700       # tiles looked at from where you came in
  NEAR = 5         # and not closer than this many steps

  class << self
    # { map id => [x, y, which text, read] }
    def placed
      $game_system.instance_variable_get(:@eclipse_placed) || $game_system.instance_variable_set(:@eclipse_placed, {})
    end

    def here
      TheEclipse.on?(:STONES) ? placed[$game_map.map_id] : nil
    end

    # Once for each map: about two in three with a name get a stone.
    def place
      id = $game_map.map_id
      return if placed.key?(id) || !TheEclipse.on?(:STONES)
      return if $game_map.display_name.empty? || id * 7919 % 10 >= 7 || $game_player.vehicle
      n = placed.values.compact.size
      return if n >= EclipseWords.stones.size
      spots = reach.select { |x, y, far| far >= NEAR && free?(x, y) }
      return if spots.size < 12                 # too small a place, or not where you can walk yet
      x, y, = spots[spots.size / 3 + (id * 104729) % (spots.size - spots.size / 3)]
      placed[id] = [x, y, n, false]
    end

    # What you can walk to, the nearest first: [x, y, steps]
    def reach
      start = [$game_player.x, $game_player.y]
      seen, line = { start => true }, [start + [0]]
      i = 0
      while i < line.size && i < FAR
        x, y, far = line[i]
        [2, 4, 6, 8].each do |d|
          nx, ny = $game_map.round_x_with_direction(x, d), $game_map.round_y_with_direction(y, d)
          next if seen[[nx, ny]] || !$game_player.passable?(x, y, d)
          seen[[nx, ny]] = true
          line << [nx, ny, far + 1]
        end
        i += 1
      end
      line
    end

    def free?(x, y)
      [[0, 0], [0, 1], [0, -1], [1, 0], [-1, 0]].all? { |a, b| $game_map.events_xy(x + a, y + b).empty? }
    end

    def on_it?
      s = here
      !!s && s[0] == $game_player.x && s[1] == $game_player.y
    end

    def read
      s = here
      boxes = [["\\C[10]Carved into the stone:\\C[0]"] + EclipseWords.stones[s[2]]]
      unless s[3]
        s[3] = true
        souls = TheEclipse.hero.level * 40
        $game_party.gain_gold(souls)
        boxes << ["Something was left under it: #{souls} Souls."]
        TheEclipse.count(:@eclipse_stones)
      end
      TheEclipse.run_boxes(boxes, "Book1")
    end
  end
end

class Game_Player < Game_Character
  alias eclipse_check_action_event check_action_event
  def check_action_event
    done = eclipse_check_action_event
    return done if done || !EclipseStones.on_it? || !TheEclipse.free?
    EclipseStones.read
    true
  end
end

class Spriteset_Map
  alias eclipse_create_characters create_characters
  def create_characters
    eclipse_create_characters
    @eclipse_stone = Sprite.new(@viewport1)
    @eclipse_stone.bitmap = EclipseStones.picture
    @eclipse_stone.ox, @eclipse_stone.oy = 16, 32
    @eclipse_stone.z = 20
    @eclipse_stone.visible = false
  end

  alias eclipse_update_characters update_characters
  def update_characters
    eclipse_update_characters
    return unless @eclipse_stone
    s = EclipseStones.here
    @eclipse_stone.visible = !!s
    return unless s
    @eclipse_stone.x = $game_map.adjust_x(s[0]) * 32 + 16
    @eclipse_stone.y = $game_map.adjust_y(s[1]) * 32 + 32
    @eclipse_beat = @eclipse_beat.to_i + 1
    @eclipse_stone.opacity = s[3] ? 90 : 190 + (Math.sin(@eclipse_beat * 0.06) * 65).to_i
  end

  alias eclipse_dispose_characters dispose_characters
  def dispose_characters
    eclipse_dispose_characters
    if @eclipse_stone
      @eclipse_stone.bitmap.dispose
      @eclipse_stone.dispose
      @eclipse_stone = nil
    end
  end
end

module EclipseStones
  # Three crooked lines of letters, scratched into the ground and glowing.
  def self.picture
    b = Bitmap.new(32, 32)
    (-15...15).each { |x| h = (Math.sqrt(225 - x * x) * 0.6).to_i; b.fill_rect(16 + x, 17 - h, 1, h * 2, Color.new(200, 30, 10, 60)) }
    [[6, 10, [3, 5, 2, 6]], [4, 16, [6, 2, 4, 3, 2]], [8, 22, [2, 5, 4]]].each do |x, y, words|
      words.each_with_index do |w, i|
        b.fill_rect(x, y + i % 2, w, 1, Color.new(255, 150, 80))
        b.fill_rect(x + w / 2, y - 2 + i % 2, 1, 4, Color.new(255, 90, 40))
        x += w + 1
      end
    end
    b
  end
end

#==============================================================================
# ** EclipsePlate - the name of a place as you come in, and what is said of it
#==============================================================================
module EclipsePlate
  FRAMES = 200
  Y      = 128

  def self.show(area)
    return if area == @last
    @last = area
    hide
    @area, @timer = area, FRAMES
  end

  def self.update
    return unless @timer.to_i > 0
    draw unless @sprite
    @timer -= 1
    @sprite.visible = !$game_message.busy?
    @sprite.opacity = [255, @timer * 6, (FRAMES - @timer) * 8].min
    hide if @timer <= 0
  end

  def self.draw
    @sprite = Sprite.new
    @sprite.z = 9000
    @sprite.y = Y
    w = Graphics.width
    b = @sprite.bitmap = Bitmap.new(w, 84)
    EclipseInk.fade(b, 0, 0, w, 84, Color.new(6, 0, 8), 200)
    EclipseInk.fade(b, 0, 46, w, 1, Color.new(200, 60, 40), 255)
    b.font.size = 32
    b.font.color = Color.new(245, 225, 205)
    b.draw_text(0, 6, w, 38, @area, 1)
    b.font.size = 19
    b.font.color = Color.new(215, 130, 105)
    b.draw_text(0, 50, w, 26, EclipseWords.place(@area), 1)
  end

  def self.hide
    @timer = 0
    return unless @sprite
    @sprite.bitmap.dispose
    @sprite.dispose
    @sprite = nil
  end

  def self.forget; @last = nil; hide; end
end

class Window_MapName < Window_Base
  alias eclipse_open open
  def open
    return eclipse_open unless TheEclipse.on?(:LOOK) && EclipseWords.on?
    area = $game_map.display_name
    EclipsePlate.show(area) if $game_map.name_display && !area.empty?
    self
  end
end

#==============================================================================
# ** "The Mark" in the main menu: keepsakes, the hunters, the rules, a guide
#==============================================================================
class Window_MenuCommand < Window_Command
  alias eclipse_add_original_commands add_original_commands
  def add_original_commands
    eclipse_add_original_commands
    add_command("The Mark", :eclipse_mark) if TheEclipse.on?
  end
end

class Scene_Menu < Scene_MenuBase
  alias eclipse_create_command_window create_command_window
  def create_command_window
    eclipse_create_command_window
    @command_window.set_handler(:eclipse_mark, method(:eclipse_open_mark))
  end

  def eclipse_open_mark; SceneManager.call(Scene_EclipseMark); end
end

class Window_EclipsePages < Window_HorzCommand
  PAGES = [["Keepsakes", :keepsakes], ["The Hunt", :hunt], ["Rules", :rules], ["Guide", :guide]]

  def window_width; Graphics.width; end
  def col_max; PAGES.size; end
  def make_command_list; PAGES.each { |name, page| add_command(name, page) }; end

  attr_accessor :body
  def update
    super
    @body.page = PAGES[index][1] if @body && index >= 0
  end
end

class Window_EclipseMark < Window_Selectable
  attr_reader :page
  attr_accessor :foot

  LEVEL_NAMES = [[:partial, "Partial eclipse"], [:total, "Total eclipse"], [:black_sun, "Black sun"]]

  def initialize(y, height)
    super(0, y, Graphics.width, height)
    self.page = :keepsakes
  end

  def page=(page)
    return if page == @page
    @page = page
    @rows = make_rows
    create_contents
    self.top_row = 0
    refresh
    say
  end

  def item_max; @rows ? @rows.size : 0; end

  # Each row: name, what stands on the right, the text below, bright?
  def make_rows
    case @page
    when :keepsakes
      EclipseKeepsakes::ALL.map do |id, deed, n|
        name, effect, lore = EclipseWords.keepsake(id)
        if EclipseKeepsakes.owned.include?(id)
          [name, EclipseKeepsakes.worn.include?(id) ? "worn" : "", [effect, lore], true]
        else
          [deed ? name : "?", deed ? "#{[TheEclipse.kept(deed), n].min} of #{n}" : "", [EclipseWords.deed(id), ""], false]
        end
      end
    when :hunt  then hunt_rows
    when :rules
      [["How hard", LEVEL_NAMES.find { |l, _| l == TheEclipse.opt(:LEVEL) }.to_a[1].to_s, EclipseWords::RULES[:LEVEL], true]] +
        EclipseWords::RULES.keys.drop(1).map { |k| [EclipseWords::RULES[k][0], TheEclipse.opt(k) ? "on" : "off", EclipseWords::RULES[k].drop(1), TheEclipse.opt(k)] }
    else
      EclipseWords::GUIDE.map { |name, *text| [name, "", text, true] }
    end
  end

  def hunt_rows
    rows = EclipseHunters::ALL.map do |id, h|
      met, left, dead = EclipseHunters.log[id] || [0, 1.0, false]
      name = met > 0 ? h[:name] : id == EclipseHunters::LAST && EclipseHunters.slain.size < 4 ? "?" : "Something out there"
      [name, dead ? "dead" : met > 0 ? "#{(left * 100).ceil}% left" : "not met",
       met > 0 ? [h[:kit][0].sub(/\A./) { |c| c.upcase } + ".", EclipseWords.hunter(id)[dead ? 6 : [met, 3].min - 1][0]] : ["It only comes during the Feast.", ""], met > 0 && !dead]
    end
    rows + [["Attacks answered", :@eclipse_answers], ["Enemies broken", :@eclipse_breaks], ["Deathblows", :@eclipse_deathblows],
            ["Bosses beaten", :@eclipse_bosses], ["Fights won during the Feast", :@eclipse_feasts], ["Stones read", :@eclipse_stones],
            ["Companions offered", :@eclipse_offerings], ["Times you've died", :@eclipse_falls]].map { |n, key| [n, TheEclipse.kept(key).to_s, ["", ""], true] }
  end

  def draw_item(i)
    name, right, _, bright = @rows[i]
    rect = item_rect_for_text(i)
    change_color(normal_color, bright)
    draw_text(rect.x, rect.y, rect.width - 170, line_height, name)
    change_color(right == "worn" || right == "on" ? power_up_color : system_color, bright)
    draw_text(rect.x + rect.width - 170, rect.y, 170, line_height, right, 2)
  end

  def select(index)
    super
    say
  end

  def say(text = nil)
    return unless @foot
    text ||= index >= 0 && @rows[index] ? @rows[index][2].join("\n") : EclipseWords::PAGES[@page]
    @foot.set_text(text)
  end

  def current_item_enabled?; true; end

  # Confirm: wear, switch. What came of it is said below.
  def choose
    case @page
    when :keepsakes
      id = EclipseKeepsakes.ids[index]
      return refuse("You don't have that one.") unless EclipseKeepsakes.owned.include?(id)
      case EclipseKeepsakes.toggle(id)
      when :far  then return refuse("Only near a bonfire.")
      when :full then return refuse("You can wear #{EclipseKeepsakes.slots}. Take one off first.")
      end
    when :rules
      if index == 0
        levels = LEVEL_NAMES.map { |l, _| l }
        TheEclipse.set_opt(:LEVEL, levels[((levels.index(TheEclipse.opt(:LEVEL)) || 1) + 1) % levels.size])
      else
        key = EclipseWords::RULES.keys[index]
        TheEclipse.set_opt(key, !TheEclipse.opt(key))
      end
    end
    $game_party.members.each { |m| m.refresh }
    @rows = make_rows
    refresh
    say
  end

  def refuse(text)
    Sound.play_buzzer
    say(text)
  end
end

# Three lines, a little smaller than the game's own help.
class Window_EclipseFoot < Window_Base
  SIZE = 19

  def initialize
    super(0, 0, Graphics.width, fitting_height(3))
    self.y = Graphics.height - height
  end

  def set_text(text)
    return if text == @text
    @text = text
    contents.clear
    contents.font.size = SIZE
    text.split("\n").each_with_index do |line, i|
      change_color(i == 0 ? normal_color : system_color)
      draw_text(4, i * line_height, contents.width - 8, line_height, line)
    end
  end
end

class Scene_EclipseMark < Scene_MenuBase
  def start
    super
    @foot  = Window_EclipseFoot.new
    @pages = Window_EclipsePages.new(0, 0)
    @body  = Window_EclipseMark.new(@pages.height, Graphics.height - @pages.height - @foot.height)
    @body.foot = @foot
    @pages.body = @body
    @pages.set_handler(:ok, method(:into_page))
    @pages.set_handler(:cancel, method(:return_scene))
    @body.set_handler(:ok, method(:on_choose))
    @body.set_handler(:cancel, method(:out_of_page))
    @body.say
  end

  def into_page
    @body.select(0)
    @body.activate
  end

  def on_choose
    @body.choose
    @body.activate
  end

  def out_of_page
    @body.unselect
    @body.say
    @pages.activate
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
    update_fires
    update_eyes
  end

  # Set as if you'd just come in: no fading, for a new map.
  def arrive
    @eyes.each { |e| e[:life] = 0 } if @eyes
  end

  #--------------------------------------------------------------------------
  # * Bonfires and torches glow through the dark
  #--------------------------------------------------------------------------
  FIRES = 6

  def update_fires
    unless TheEclipse.on?(:LOOK) && TheEclipse.on?(:DARKNESS)
      @fires.each { |s| s.visible = false } if @fires
      return
    end
    unless @fires
      @glow = soft_light(96, [255, 130, 50])
      @fires = Array.new(FIRES) { s = Sprite.new; s.bitmap = @glow; s.ox = s.oy = 96; s.z = DARK_Z + 1; s.blend_type = 1; s }
    end
    @flicker = @flicker.to_i + 1
    if @lit.nil? || @flicker % 20 == 1
      @lit = $game_map.events.values.select { |e| e.character_name =~ /flame/i && !e.transparent && !e.eclipse_erased? }.
             sort_by { |e| (e.screen_x - Graphics.width / 2).abs + (e.screen_y - Graphics.height / 2).abs }.first(FIRES)
    end
    @fires.each_with_index do |s, i|
      e = @lit[i]
      s.visible = !!e
      next unless e
      s.x, s.y = e.screen_x, e.screen_y - 18
      s.opacity = @fade * (150 + Math.sin(@flicker * 0.11 + i * 2) * 26 + Math.sin(@flicker * 0.37 + i) * 14) / 255
      s.zoom_x = s.zoom_y = 1.0 + Math.sin(@flicker * 0.07 + i) * 0.05
    end
  end

  def soft_light(r, rgb)
    b = Bitmap.new(r * 2, r * 2)
    32.times { |i| disc(b, r, r, r * (32 - i) / 32, Color.new(rgb[0], rgb[1], rgb[2], i * i * 200 / 1024), 1) }
    b
  end

  #--------------------------------------------------------------------------
  # * Eyes in the dark, once the sun is low. They close when you come nearer.
  #--------------------------------------------------------------------------
  def update_eyes
    low = TheEclipse.step - 2
    unless low > 0 && TheEclipse.on?(:LOOK) && TheEclipse.on?(:DARKNESS) && quiet? && !TheEclipse.feast_troops.empty?
      @eyes.each { |e| e[:sprite].visible = false } if @eyes
      return
    end
    unless @eyes
      @eye_bitmap = Bitmap.new(16, 6)
      [0, 11].each { |x| @eye_bitmap.fill_rect(x, 1, 5, 3, Color.new(190, 10, 10)); @eye_bitmap.fill_rect(x + 1, 2, 3, 1, Color.new(255, 190, 110)) }
      @eyes = Array.new(6) { s = Sprite.new; s.bitmap = @eye_bitmap; s.ox, s.oy = 8, 3; s.z = DARK_Z + 2; { :sprite => s, :life => 0, :wait => rand(200) } }
    end
    @eyes.each_with_index { |e, i| i < low * 2 ? update_eye(e) : e[:sprite].visible = false }
  end

  def update_eye(e)
    s = e[:sprite]
    if e[:life] <= 0
      s.visible = false
      e[:wait] -= 1
      return if e[:wait] > 0
      turn, far = rand(628) / 100.0, 190 + rand(130)
      e[:x] = $game_map.display_x * 32 + $game_player.screen_x + Math.cos(turn) * far
      e[:y] = $game_map.display_y * 32 + $game_player.screen_y - 16 + Math.sin(turn) * far * 0.8
      e[:life], e[:wait] = 150 + rand(200), 60 + rand(240)
      e[:all] = e[:life]
    end
    e[:life] -= 1
    s.x, s.y = e[:x] - $game_map.display_x * 32, e[:y] - $game_map.display_y * 32
    near = Math.sqrt((s.x - $game_player.screen_x) ** 2 + (s.y - $game_player.screen_y + 16) ** 2)
    e[:life] = [e[:life], 12].min if near < 130
    s.opacity = [e[:life] * 18, (e[:all] - e[:life]) * 10, 235].min
    s.zoom_y = e[:life] % 90 < 5 ? 0.2 : 1.0         # a blink
    s.visible = true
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
    @fires.each { |s| s.dispose } if @fires
    @glow.dispose if @glow
    @eyes.each { |e| e[:sprite].dispose } if @eyes
    @eye_bitmap.dispose if @eye_bitmap
    @fires = @eyes = @glow = @eye_bitmap = nil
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
    EclipsePlate.update
    EclipseInk.update
    return unless TheEclipse.on? && TheEclipse.free?
    EclipseStones.place
    TheEclipse.tell_now
    TheEclipse.intro
  end

  alias eclipse_terminate terminate
  def terminate
    eclipse_terminate
    @eclipse_sky.dispose if @eclipse_sky
    @eclipse_sky = nil
    EclipseBanner.hide
    EclipsePlate.hide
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
    @eclipse_ember = Bitmap.new(3, 3)
    @eclipse_ember.fill_rect(0, 0, 3, 3, Color.new(255, 110, 40))
    @eclipse_embers = Array.new(6 + 4 * TheEclipse.step) do |i|
      s = Sprite.new(@viewport1)
      s.bitmap, s.blend_type = @eclipse_ember, 1
      s.x, s.y, s.z = rand(Graphics.width), rand(Graphics.height), i % 3 == 0 ? 210 : 5
      s.zoom_x = s.zoom_y = [0.7, 1.0, 1.4][i % 3]
      s
    end
  end

  alias eclipse_update_viewports update_viewports
  def update_viewports
    eclipse_update_viewports
    TheEclipse.stain(@viewport1.tone, 50 + 10 * TheEclipse.step) if TheEclipse.on?(:LOOK)
    return unless @eclipse_sun
    @eclipse_beat = @eclipse_beat.to_i + 1
    @eclipse_sun.opacity = 225 + (Math.sin(@eclipse_beat * 0.04) * 30).to_i
    @eclipse_embers.each_with_index do |s, i|
      s.y -= 1 if (@eclipse_beat + i) % (i % 3 + 1) == 0
      s.x += (Math.sin((@eclipse_beat + i * 40) * 0.03) * 1.6).round if @eclipse_beat % 2 == 0
      s.opacity = 120 + (Math.sin(@eclipse_beat * 0.1 + i) * 110).to_i
      s.x, s.y = rand(Graphics.width), Graphics.height if s.y < -4
    end
  end

  alias eclipse_dispose dispose
  def dispose
    if @eclipse_sun
      @eclipse_sun.bitmap.dispose
      @eclipse_sun.dispose
      @eclipse_sun = nil
      @eclipse_embers.each { |s| s.dispose }
      @eclipse_ember.dispose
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

  # The title's foreground: a hill where swords stand for graves, and one slab
  # of iron with somebody resting against it.
  def self.hill
    w, h = Graphics.width, Graphics.height
    b, ink = Bitmap.new(w, h), Color.new(5, 1, 7)
    top = lambda { |x| (h - 58 - 66 * Math.exp(-((x - w * 0.74) / 150.0) ** 2) - 26 * Math.exp(-((x - w * 0.1) / 110.0) ** 2) + Math.sin(x * 0.11) * 2 + Math.sin(x * 0.043) * 4).to_i }
    w.times { |x| y = top.call(x); b.fill_rect(x, y, 1, h - y, ink) }
    # [x, length, lean]: the graves
    [[26, 44, 0.12], [66, 58, -0.1], [104, 38, 0.2], [148, 50, 0.05], [196, 34, -0.18], [246, 40, 0.1], [300, 32, -0.06],
     [352, 46, 0.16], [398, 60, -0.12], [560, 56, 0.14], [598, 42, -0.16], [626, 52, 0.06]].each do |x, long, lean|
      y0 = top.call(x) + 8
      long.times { |d| b.fill_rect((x + lean * d).to_i - 1, y0 - d, d < long - 12 ? 4 : 2, 1, ink) }
      gx, gy = (x + lean * (long - 13)).to_i, y0 - long + 13
      b.fill_rect(gx - 8, gy, 18, 3, ink)
    end
    # The slab: far too big for anybody.
    x, y0, long, lean = 474, top.call(474) + 12, 190, 0.2
    long.times do |d|
      wide = d > long - 34 ? 5 : 24
      wide = 40 if d.between?(long - 40, long - 34)
      cx = x + lean * d
      b.fill_rect((cx - wide / 2).to_i, y0 - d, wide, 1, ink)
      b.fill_rect((cx - wide / 2).to_i, y0 - d, 1, 1, Color.new(190, 50, 35)) if d.between?(12, long - 40)     # the sun on its edge
    end
    # Somebody sitting against it, with a cloak.
    sx, sy = 452, top.call(452) + 6
    46.times { |d| half = 5 + (46 - d) * 0.42; b.fill_rect((sx - half + d * 0.18).to_i, sy - d, (half * 1.7).to_i, 1, ink) }
    (-8..8).each { |d| r = Math.sqrt(64 - d * d).to_i; b.fill_rect(sx + 4 - r, sy - 50 + d, r * 2, 1, ink) }
    # Crows.
    [[92, 120, 9], [130, 92, 7], [540, 88, 9], [584, 124, 7], [506, 60, 6]].each do |cx, cy, s|
      (0..s).each { |d| [-1, 1].each { |side| b.fill_rect(cx + side * d * 2, cy - (Math.sin(d * 3.1 / s) * s * 0.7).to_i, 2, 2, ink) } }
    end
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
    update_words
    update_sparks
  end

  # A band that's gone at both ends.
  def self.fade(b, x, y, w, h, color, alpha)
    clear = Color.new(color.red, color.green, color.blue, 0)
    full  = Color.new(color.red, color.green, color.blue, alpha)
    b.gradient_fill_rect(x, y, w / 3, h, clear, full)
    b.fill_rect(x + w / 3, y, w - w / 3 * 2, h, full)
    b.gradient_fill_rect(x + w - w / 3, y, w / 3, h, full, clear)
  end

  #--------------------------------------------------------------------------
  # * A word that rises over the fight: DEFLECTED, BROKEN, TOLL 2 OF 3
  #--------------------------------------------------------------------------
  def self.word(text, x, y, rgb)
    return unless $game_party.in_battle
    s = Sprite.new
    s.z = Z + 6
    b = s.bitmap = Bitmap.new(300, 34)
    b.font.size = 25
    b.font.bold = true
    b.font.color = Color.new(*rgb)
    b.font.out_color = Color.new(20, 0, 0, 255)
    b.draw_text(0, 0, 300, 34, text, 1)
    s.ox = 150
    s.x = [[x, 130].max, Graphics.width - 130].min
    (@words ||= []).each { |w| w[0].y -= 26 if (w[0].y - y).abs < 26 && (w[0].x - s.x).abs < 200 }   # room for the new one
    s.y = y
    @words << [s, 55]
  end

  def self.update_words
    return unless @words && @words.any?
    @words.each do |w|
      w[1] -= 1
      w[0].y -= 1 if w[1] > 38 || w[1] % 3 == 0
      w[0].opacity = w[1] * 14
      w[0].zoom_x = w[0].zoom_y = 1.0 + [w[1] - 48, 0].max * 0.08
    end
    gone, @words = @words.partition { |w| w[1] <= 0 }
    gone.each { |w| w[0].bitmap.dispose; w[0].dispose }
  end

  # Iron on iron.
  def self.sparks(x, y)
    return unless TheEclipse.on?(:BLOOD)
    unless @spark
      @spark = Bitmap.new(4, 4)
      @spark.fill_rect(0, 0, 4, 4, Color.new(255, 170, 60))
      @spark.fill_rect(1, 1, 2, 2, Color.new(255, 250, 220))
    end
    @flying ||= []
    18.times do
      s = Sprite.new
      s.bitmap, s.z, s.blend_type = @spark, Z + 4, 1
      turn, fast = rand(628) / 100.0, 3 + rand(60) / 10.0
      @flying << [s, x.to_f, y.to_f, Math.cos(turn) * fast, Math.sin(turn) * fast - 2, 18 + rand(12)]
    end
  end

  def self.update_sparks
    return unless @flying && @flying.any?
    @flying.each do |f|
      f[1] += f[3]
      f[2] += f[4]
      f[4] += 0.35
      f[5] -= 1
      f[0].x, f[0].y, f[0].opacity = f[1], f[2], f[5] * 14
    end
    gone, @flying = @flying.partition { |f| f[5] <= 0 }
    gone.each { |f| f[0].dispose }
  end

  #--------------------------------------------------------------------------
  # * Things the fight stops for
  #--------------------------------------------------------------------------
  def self.hold(frames, skip = true)
    scene = SceneManager.scene
    return unless scene.is_a?(Scene_Battle)
    frames.times do |i|
      yield i if block_given?
      scene.update_basic
      break if skip && i > 12 && Input.trigger?(:C)
    end
  end

  # A name across the screen, and what's said of it.
  def self.card(small, big, frames = 80)
    return unless TheEclipse.on?(:LOOK) && SceneManager.scene.is_a?(Scene_Battle)
    w = Graphics.width
    s = Sprite.new
    s.z = 9500
    b = s.bitmap = Bitmap.new(w, 118)
    fade(b, 0, 0, w, 118, Color.new(4, 0, 6), 225)
    fade(b, 0, 2, w, 2, Color.new(170, 20, 20), 255)
    fade(b, 0, 114, w, 2, Color.new(170, 20, 20), 255)
    b.font.size = 40
    b.font.color = Color.new(250, 235, 220)
    b.draw_text(0, 14, w, 52, big, 1)
    b.font.size = 21
    b.font.color = Color.new(225, 90, 70)
    b.draw_text(0, 70, w, 30, small, 1)
    s.oy = 59
    s.y = 200
    hold(frames) do |i|
      s.opacity = [i * 24, (frames - i) * 18, 255].min
      s.zoom_y = [0.2 + i * 0.1, 1.0].min
    end
  ensure
    if s
      s.bitmap.dispose
      s.dispose
    end
  end

  # The blow after a broken guard: the world in black and white, one cut.
  def self.deathblow(enemy)
    clear_words
    slash
    spatter if TheEclipse.on?(:BLOOD)
    Audio.se_play("Audio/SE/Slash7", 100, 70) rescue nil
    unless TheEclipse.on?(:LOOK) && SceneManager.scene.is_a?(Scene_Battle)
      return word("DEATHBLOW", enemy.screen_x, 130, [255, 60, 40])
    end
    w, h = Graphics.width, Graphics.height
    s = Sprite.new
    s.z = 9400
    b = s.bitmap = Bitmap.new(w, h)
    b.fill_rect(0, 0, w, h, Color.new(0, 0, 0))
    cut = lambda { |y| 250 - (y - 240) * 0.55 + (enemy.screen_x - 250) }          # x of the cut at this height
    tear = [0, 0]
    (0...h).each do |y|                                                            # thick in the middle, with a torn edge
      tear = tear.map { |t| rand(14) == 0 ? 10 + rand(34) : t * 0.82 + rand(3) } if y % 2 == 0
      half = (1 - ((y - h / 2) / (h / 2.0)) ** 2) * 62 + 6
      b.fill_rect((cut.call(y) - half - tear[0]).to_i, y, (half * 2 + tear[0] + tear[1]).to_i, 1, Color.new(250, 246, 238))
      b.fill_rect((cut.call(y) - half * 0.12).to_i, y, [(half * 0.24).to_i, 1].max, 1, Color.new(150, 0, 0))
    end
    46.times do                                                                     # and what flies off it
      y, away, side = rand(h), 90 + rand(260), rand(2) * 2 - 1
      x, long, wide = cut.call(y) + away * side, 14 + rand(70), 1 + rand(3)
      long.times { |d| b.fill_rect((x + d * 0.55).to_i, y - d, wide, 1, Color.new(250, 246, 238, [230 - away / 2 - d, 30].max)) }
    end
    b.fill_rect(0, 0, w, 46, Color.new(0, 0, 0))
    b.fill_rect(0, h - 120, w, 120, Color.new(0, 0, 0))
    b.font.size = 44
    b.font.bold = true
    b.font.color = Color.new(225, 25, 20)
    b.draw_text(0, h - 112, w, 60, "DEATHBLOW", 1)
    hold(30, false) { |i| s.opacity = i < 20 ? 255 : (30 - i) * 25; s.x = i < 6 ? (i % 2 * 2 - 1) * 5 : 0 }
  ensure
    if s
      s.bitmap.dispose
      s.dispose
    end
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
    clear_words
    @flying.each { |f| f[0].dispose } if @flying
    @spark.dispose if @spark
    @flying = @spark = nil
  end

  def self.clear_words
    @words.each { |w| w[0].bitmap.dispose; w[0].dispose } if @words
    @words = nil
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
    @eclipse_sun.x, @eclipse_sun.y, @eclipse_sun.z = Graphics.width / 2, 150, 50
    @eclipse_hill = Sprite.new
    @eclipse_hill.z = 51
    @eclipse_hill.bitmap = EclipseInk.hill
    @eclipse_title = Sprite.new
    @eclipse_title.z = 101
    b = @eclipse_title.bitmap = Bitmap.new(Graphics.width, 40)
    b.font.size = 26
    b.font.color = Color.new(225, 60, 45)
    b.draw_text(0, 0, b.width, 40, "T H E   E C L I P S E", 1)
    @eclipse_title.y = 142
    @eclipse_ash = Array.new(34) do |i|
      s = Sprite.new
      s.bitmap = Bitmap.new(3, 3)
      s.bitmap.fill_rect(0, 0, 3, 3, i % 4 == 0 ? Color.new(240, 90, 30) : Color.new(150, 140, 145))
      s.x, s.y, s.z = rand(Graphics.width), rand(Graphics.height), 60
      s
    end
  end

  alias eclipse_title_update update
  def update
    eclipse_title_update
    return unless @eclipse_ash && !scene_changing?
    @eclipse_beat = @eclipse_beat.to_i + 1
    @eclipse_sun.opacity = 220 + (Math.sin(@eclipse_beat * 0.03) * 35).to_i
    @eclipse_ash.each_with_index do |s, i|
      s.y += 1 if @eclipse_beat % (i % 3 + 1) == 0
      s.x += (Math.sin((@eclipse_beat + i * 31) * 0.02) * 1.4).round if @eclipse_beat % 2 == 0
      s.x, s.y = rand(Graphics.width), -4 if s.y > Graphics.height
    end
  end

  alias eclipse_dispose_foreground dispose_foreground
  def dispose_foreground
    eclipse_dispose_foreground
    [@eclipse_sun, @eclipse_title, @eclipse_hill, @eclipse_ash].flatten.compact.each do |s|
      s.bitmap.dispose
      s.dispose
    end
    @eclipse_ash = nil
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
# ** EclipseWords - what people, bosses, stones and the game itself say.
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

= 「Aa…hurts……uu…aa……」
「Aa…hurts……the sun……why is it so dark……」

= 「Only a fool would step into my bedroom uncalled.
「A Marked one, tracking blood across my carpet.
 Do you know what a king does with a thing like you?
 He has it hammered flat!」

= 「I shall trample you flat!」
「Then come, fool! My iron against yours!」

= 「A filthy undead…?
「A Marked one, at the door?
 Your kind isn't invited to the ball.
 Your kind is served at it.」

= 「Be as the undead should, and dance with
「But since you've brought your iron……
 dance, then. Until something comes off!」

= 「I warned you even…
「I gave you a warning, and a door.
 You used the warning to break the door.」

= 「Lady Cinderella is establishing a demonbeast
「My lady is building a kingdom where nobody
 has to stay what they were born as.
 Look up. Even the sun has agreed.」

= 95:102 「Undead…
「Undead… There's no seat for you there.
 Yours is taken at another table.
 I can see the reservation on your skin.」

= 「You…should simply vanish.」
「So lie down. Just once. Lie down and stay.」

= 「This can't be true……
「This can't be……
 She gave me power without a bottom……
 and you just kept falling through it……!」

= 93:7 「Undead……
「You walked through four crowns to be
 here, and you're still dragging that iron.
 I heard it scrape on every step.」

= 「The fog spreading from here will steal the
「The fog takes their souls and gives them
 the shape they had inside.
 That black sun up there is not my work.
 ……It only came because it smelled mine.」

= 「This world is built on an unnatural inequality.
「A few eat. The rest are eaten.
 I swept the ashes of that feast for years,
 undead. I know every crumb of it.」

= 「I will change that…… And if some will
「I'll turn the table over. Yes, people will
 be crushed under it. They're being
 crushed under it now, only quietly.」

= 「You've been working very hard to get here.
「You've struggled so hard to get here.
 ……Rest now. I'll make it quick.」

= 93:7 「I see now……
「Even my rebellion was a dish
 they ordered……」

= 「Oh bother, you're still here?
「Still here? Then hold your breath.
 The little ones are feeding.」

= 「In that damned town the church controlled everything.
「The church burned my family, and called it light.
 So I went and learned a song about the dark.」

= 「Well, I got my revenge.
「My little grey gods went through that town like water.
 By morning it was so quiet I could hear the bells
 rust. I've never slept so well.」

= 「Sure, why not?
「Sure, why not?
 They've been staring at that Mark since you came in.」

= 「No, noo…… Don't want…to…」
「No, noo…… Not you, my little ones…not me……」

= 「Who are you and how did you get here?
「How did you climb up here, with that slab?
 What is Chameleon doing?」

= 「A beast stronger than any other, Behemoth,
「Even with the sky in this state I'm in
 a good mood. A beast stronger than any
 other, Behemoth, is on his way to me!」

= 「You plan to oppose me!?
「You raise that thing at ME!?
 I'll braid my hair with your spine!」

= 「The other princesses…how are they now…?
「The others…how are they now…?
 From up here I saw four lights in the dark.
 Then three. Then two……」

= 「Surrounded by money and servant beasts……
「Gold, silk, beasts that kneel……
 and I put a lamp in the window every night,
 in case somebody down there is lost.」

= 「A covenant……with me……? I see……
「A covenant……with me……? How warm
 your hand is…… No……that's the Mark……
 You want to enter the Lost Empire……」

= 53:5 「Liar……
「The mirror saw you……walk past them……
 with your sword……still on your back……」

= 53:5 「It's cold……
「So this is how the sun felt……」

= 「The four demonic princesses lay slain by your
「Four crowns in the mud, and you still on your feet.
 I'll go now… The Lost Empire is only a few steps away.
 If I turn back at the gate, don't think badly of me.」

= 「The wicked fog causing people turn into beasts…
「The one who breathes out this fog is
 \c[2]demonic princess Cinderella\c[0]. She is my mother.」

= 「She was a wise, gentle mother who cared for the people.
「She used to warm my hands in hers. I ran away from
 the crown, not from her. Now something has put a black
 sun over her roof, and I want to see her face.」

= 「That shithead takes pleasure in killing,
「He likes it. I've seen the ones he leaves behind.
 They're laid out neat, like a table.
 Under a sky like this, nobody even asks him why.」

= 「I'm gonna finish this.
「Tonight. While it's dark. He taught me that himself.」

= 「Killing us both, you're a big deal……」
「Both of us……ha. So it was you, in the dark……」

= 「H-he suddenly assaulted me with a blade in hand!
「H-he came out of the dark with a blade in his hand!
 Please! You, with the big iron! Help a poor old knight!」

= 「Guah…… So you're a madman too……」
「Guah…… No doubt at all…… One of us, then……」

= 「Oh, you want to kill me…?
「You raise that slab at me?
 With hands that shake like that?」

= 「……Regrettable. Very much so.」
「……A pity. I'd just gotten used to the sound
 of that iron coming down the path.」

= 10:2 「Ggha……
「Ggha…… All those Souls I beat into you……
 I've been forging my own……」

= 「……………I refuse death!
「……………No! I refuse!
 I've seen where it leads now! There's a table!
 There's a table, and they turned to look……!」

= 「Patrasche…… It's me…Nello, see?
「Patrasche…… It's me…Nello.
 It's only dark. Don't be scared of the dark.」

= 「Patrasche, don't shiver so much.
「Don't shiver so. We'll go far away, to where
 the sun still comes up. I'll carry you, if I have to.」

= 「Didn't joining in a covenant with Mother
「Stay close to Mother, Izu.
 As long as I hold you, that black thing up
 there can't have you. I won't let it.」

= 「…Don't make mother wait too much.」
「…Come home before it gets dark.
 Ah. It is dark. Then come home now.」

= Not a single speck of meat is left on
The bones have been gnawed clean, and then stacked.
Whatever ate here took its time.

= Looks like insects devoured the corpse…
Insects have been at it. They left the eyes.
The eyes are turned up, to the sky.

= His expression pale, the man is dead.
He's dead. He held a coin in front of his face
to block out the sun, and died like that.

= Trampled, he is dead.
Trampled. By something that didn't notice.

= The mirror is cloudy, nothing can be seen in it.
The mirror is clouded from the other side,
as if by breath.

= If you fall, you'll die.
It goes down a long way. Something at the bottom
is looking forward to it.

= The fluffy beast fell…
The fluffy beast fell…
It never did anybody any harm. The Mark drinks anyway.

= The fog has gathered.
The fog has gathered. It's facing you.

= “No one can escape from the ball”
“They dance on what is left of us”

= The brute lays slain.
The brute lies still. Its hand is around the hilt.
Even dead, it's struggling. You know the feeling.

= A completely ordinary bookshelf.
Books. All of them end before the sun goes out.

= It appears to be occupied.
Occupied. Whoever it is, they're holding the door
shut with both hands.

= For some reason, you can't grip the doorknob.
Your hand won't close on the doorknob.
It's the hand with the Mark.

= The gate is blocked by a barrier…
A barrier holds the gate shut.
The Mark tugs toward it, like a dog on a chain.

= \c[2]DANGER! (Turn back)\c[0]
\c[2]DANGER! (Turn back)\c[0]
The fog is thick that way, and it's hungry since noon.
Head ← for a safe road.
　　　　　　　　　　　　　　　　Witch Dorothy

= The time has come.
Your chair is ready.
You're cordially invited into the Lost Empire.

= ―Public notice.
―Public notice. The sun has not gone out.
Anyone who says so is sick, and will be collected.

= The disease the rats brought is spreading.
The disease the rats brought is spreading.
Unless instructed by the Church, all residents
are prohibited from going outside, or looking up.

= Disobedience and signs of disease will be met
Disobedience, signs of disease, and marks on the skin
that will not close are met with a swift purge.
　
　　　　　　　　　　　　　　　―Cathedral of Elixir

= You really can't raise demonbeasts, huh.
You really can't raise demonbeasts, huh.
It was the size of a lizard. It's grown an arm's length
every night since the sun started going.

= My stupid brothers haven't noticed it yet,
My brothers haven't noticed, but \c[2]Behemoth\c[0] isn't
satisfied with fodder anymore. It stands at the fence
at night and counts us. Sooner or later it'll turn
its fangs on us, there's no mistaking it.

= The corpse of your longtime foe Helkaiser has
Helkaiser falls apart into dust. Three times he got up
for you. Nobody else in this land ever did.
He won't be reviving anymore.

= A tale of siblings abandoned by their mother in famine.
Two children were left in a wood in a hungry year.
The house was made of cake, the oven of iron.

= The monster the three pigs raised escaped and devoured
They built against the wolf outside, of straw and wood
and brick, and fed the one in the shed.

= There was a king clad in impregnable iron armor. But
A king had armor nothing could pierce. In time there was
nothing left inside it worth piercing.

= Meow-meow-meow, we're strong.
Many small things in one big suit of iron.
That's how anybody becomes a knight.

= A poor boy was abandoned by his mother with some beans.
A hungry boy ate what he was told to plant.
It grew anyway. It had good soil.

= Peter Pan will come for kids who stay up late. Forever he'll
He comes for children who stay up late. It's late now.
Look, even now he may be outside…

= For a thousand nights Sinbad sailed through the seven seas.
A thousand nights he sailed. Then came one night
that didn't end, and he called it an ocean.

= The Jinn said 「I'll grant any one of your desires」.
The Jinn granted wishes. A clever man wished to be
the Jinn. Ask him, if you can, how clever he feels.

= Do not release him, for he is a weapon of slaughter.
They locked up a weapon that could weep.
A prince opened the cage. Only the weapon came out.

= One day the wind fought with the sun. For three days
The wind and the sun fought over a traveler's coat.
The sun won, that time.

= Alice noticed it. This wonderful world is fake.
Alice noticed it. The tea was cold, the guests were
painted, and there was one chair too many.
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

  # The same people, every other time you've rested.
  TALK2 = <<'TEXT'
@ ri-hu
「The trees here lean away from you now.
 I told them you're nice. They said
 they know. They said that's not it.」

「I made you a crown out of leaves!
 ……Oh. They've gone black already.
 They were green when I picked them.」

「Hold my hand. Tighter. If you feel
 more than five fingers, let go.」

@ gu-su
「I had a map with every road in this
 country. This morning there was
 a new one on it. I didn't draw it.」

「You always bring back the lamp I lent
 you, and never the oil. I'm starting
 to think you drink it.」

「I'll give you every coin I have
 if you tell me that was the wind.
 ……You're not taking the coin.」

@ jnnu
「They burned me once for hearing voices.
 It's strange. Now everybody hears them,
 and I'm the only one who doesn't.」

「Your guard is low on the left. I say so
 because the thing behind you has
 noticed as well.」

「Fire doesn't frighten me anymore.
 But I do wonder who's holding
 the torch, up there.」

@ doro
「I put a slip of your skin under glass.
 It was gone by morning, and the glass
 had tooth marks. From the inside.」

「Magic runs downhill, toward whatever is
 lowest. Lately mine runs up.」

「I calculated how long we have. Then
 I burned the paper. You're welcome.」

@ miranda
「You swing like someone falling……
 Every time, you catch yourself with
 the blade…… I could watch all day……」

「Heads are heavier in the dark……
 Did you know……?」

「Something out there has a longer reach
 than mine…… I want to meet it……」

@ biku
「I counted your scars while you slept,
 Master. I stopped at a hundred. The
 ones below had started to overlap.」

「There were crumbs on the step this
 morning, and a chair moved. I know how
 I leave my chairs, Master.」

「If I ever call you by your name, Master,
 and not "Master", please don't open
 the door.」

@ kata
「I used to ask God why. Now I only ask
 Him to stay in the room.」

「The wheel broke when they tied me to it.
 People call that a miracle. I think
 it was only tired of turning.」

「Say it with me. "The light shineth in
 darkness." Louder. They don't
 like the part that comes after.」

@ eruma
「Elma drew the sun, so nobody forgets.
 It's round. That's all Elma remembers.」

「The dark is just the inside of a very
 big coat. Elma's mother had a coat.」

「\n[1] is warm. Elma will stand here.
 Only until it's morning.」

@ aka
「Poro won't go near your sword.
 He says it's asleep, and he doesn't
 want to be the one who wakes it.」

「I left the path once to pick flowers.
 Everybody blames the wolf.
 Nobody asks who made the path.」

「He's stopped growling. Poro always
 growls. ……Stay close.」

@ 祈り主
「Men come here to be made strong. You're the first
 who came because he couldn't stop.」

「I've beaten Souls into a thousand of you. Do you want
 to know how many brought me one good story?
 ……Neither do I. Go rest.」

「I can hold the forest. I can't hold the sky.
 Don't you dare die out there tonight. It draws more.」

@ 心折れた勇者
「You sleep sitting up, don't you? With your back to
 something. We all did. It doesn't help.」

「He asked me to come along, you know. The captain.
 I said I'd twisted my ankle. I hadn't.」

「I'm not broken. I'm only holding very still.
 They look for the ones that move.」

@ 鍛冶屋ロプス
「Good iron remember every hit. Bad iron remember too.
 Just not tell you.」

「You bring sword. Sword bring you?
 ……Rops not sure anymore.」

「Anvil ring by itself. Rops hit it. Now it stop.」

@ 教戒師エズワルド
「I read the last rites for eleven people this week.
 Nine of them thanked me. By the next morning.」

「Confess, traveler. Not to me. Say it to the ground.
 It has been so terribly eager to hear from us.」

「I've put my books in order and my name on a stone.
 Don't look at me like that. The mason was still alive,
 it seemed a shame to waste him.」

@ 名も無き商人
「I had a name when I came to this country. I sold it for
 two sacks of flour. Best trade I ever made.」

「Buy the bandages. Not because you need them.
 Because the ones who don't buy never come back.」

「There's a customer behind you. He's been waiting since
 yesterday. He hasn't blinked.」

@ 亀騎士アダマン
「You and I, friend, we're both only honest when
 we swing. Hahaha. A joke. A joke.」

「I found a village with all its candles lit and nobody
 in it. I sat down and finished their supper.
 One mustn't waste, in times like these.」

「When it's this dark I hum a little. So that they know
 I'm coming. It's more fun when they know. ……Ahem.」

@ 兎騎士ルミラージ
「I can tell you who walked here by the sound they leave.
 You drag your left. And you don't walk alone.」

「Never sleep twice in one place, never eat what's still
 warm, and never, ever answer when it knocks politely.」

「My ears are ringing. No. That's a bell. Who in hell
 rings a bell at an hour like this?」

@ 呪術師ケト
「People ask if it hurts, being bones. Only when it rains.
 And when I remember my wife's cooking. Kuhuhu.」

「I knew a fellow with a Mark like that. Cheerful sort.
 He's in the wall over there. Some of him's in that one.」

「If they catch you, think of something boring. Taxes.
 They lose their appetite. That's how I got away.」

@ 放浪騎士イズ
「I once swore to walk until I found a place where
 nobody bows. I found one. Nobody there had a neck.」

「I dreamed I was king. All my knights were chairs.」

「Listen. When this is over, I'd like to drink something
 cheap with you, somewhere badly lit by a real sun.」

@ 陰月の騎士オーエンティウス
「I've changed my banner four times. Nobody has
 ever changed that thing on your skin, I take it.」

「Do you know why I fight at night? Because then I can
 tell myself I didn't see who it was.」

「There's a line, it turns out. I've found it at last.
 It runs exactly along the edge of this dark.」

@ 黒の審判者ハイン
「I offered it your soul for a fair price. The dark.
 It laughed. I've never been laughed at by weather.」

「You owe me for yesterday. I took one off your back,
 it was already halfway in. Kekeke. You didn't notice.」

「If I say "run", don't ask which of us I'm talking to.」

@ 喋る花
「You stepped on my shadow, bum. It was my last one.」

「You know what the others do for light? They moved.
 To wherever the screaming is. Tacky.」

「Bum? ……Bum. Stand there. No, in front of me.
 There. Now it'll see you first. Perfect.」
TEXT

  # A boss at half HP, by its name. The others take one of OTHERS.
  BOSSES = <<'TEXT'
@ Drake Helkaiser
The scales split, and there are eyes underneath.
@ Cursed Brother Hansel
「More! MORE! The sun was only
 the first bite!」
@ Cursed Sister Gretel
「Brother, look. It knows how to bleed.
 Tee-hee.」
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
「So the Mark chose you, and not me?
 ……How dull. Come, let's find out
 what it saw in you.」
@ Torture Queen Elisabeth Bathory
「Scream for me. No? Then I'll teach
 you the scale, one bone at a time.」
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
@ Princess Frog
「Three hundred and forty-six, and every
 one of them broke. You won't break,
 will you? Ribbit?」
@ Hair Princess Rapunzel
「Nobody leaves the tower!
 NOBODY LEAVES!」
Her hair is moving, and there isn't any wind.
@ Little Mermaid
Behind her smile there's another one, with more teeth.
The water in the room begins to rise.
@ Snow White
「Mirror……who is the last one……
 standing……」
@ Demon Queen Cinderella
The clock strikes twelve. It doesn't stop at twelve.
@ Ash-clad Princess Cinderella
「You smell of the kitchen. Of ash, and
 of work. ……It's a shame.
 You'd have understood me.」
@ Pied Piper of Elixir
He plays a note so low that only the ground hears it.
The ground gets up.
@ Hare Knight L-Mi'raj
「You're louder than you think, friend!
 I can hear which side you're afraid on!」
@ Tortoise Knight Adaman
「Splendid. Splendid! Do you know how long it's been
 since anybody made me take my time?」
@ Ugly Duckling
「Finally. Finally a loud one.」
@ The Beanstalk Jack
Roots tear out of his arms and find the ground.
They're thirsty.
@ Peter Pan
「You got old. Everybody I like gets old!」
@ Beast Adam
For the length of a breath there's a man in its eyes.
Then he closes them for you.
@ La Belle
「He's not a beast! He never was! WE are!」
@ Leaf
「Hihi. You're really trying, aren't you?」
@ Red Hood
「There's the wolf. I knew he was in here
 somewhere.」
You aren't sure which of you she means.
@ Poro
He doesn't want to. You can see it.
He's going to, anyway, for her.
@ Blacksmith Rops
「Hah! Rops make good sword! Hit again!
 Rops want see how good!」
@ Prayer Master
「There it is! That's what I hammered into you!
 Now show me what you put in there yourself!」
@ Knight of the Sun Apollo
「My sun is gone, so I'll be what's left of it!」
@ Knight of the Wind Boreas
The wind turns. It has changed sides,
and it's taking your breath along.
@ Black Condemner Miranda
「Oh…… You're the one……
 You're the one I've been practicing for……」
@ Black Arbiter Hein
「Keke… Do you know what I weigh first? The hope.
 It's always the heaviest part.」
@ Black Chaplain Ezwald
「I absolve me! I absolve me! I ABSOLVE ME!」
Nobody answers.
@ Marionette Boy Pinocchio
「Oh! You're coming apart so beautifully!
 Do hold still, I want to see how it's done!」
@ Saint Catherine
The wheel rises behind her, broken and burning,
and this time it's hers.
@ Demonbeast Mary Sue
「This isn't how it goes! I know how it goes!
 I WROTE HOW IT GOES!」
@ Black Judge Baphomet
「Objection? Overruled～♪」
@ Shadowmoon Knight Oentius
「So this is what it's like, to be on the losing side.
 It has better company than I thought.」
@ Sinner Wilt
「I can do it! I can do anything! WATCH ME!」
He's crying.
@ Demonbeast Wilt
What's left of him doesn't remember what it was
afraid of. You do. You can see it standing there.
@ Divine Mistake Lilith
She opens like a book in which every page is torn.
@ Black Goat Baphomet
The gavel falls. It keeps on falling.
TEXT

  OTHERS = [
    "It looks up at the black sun.\nThe black sun looks back.",
    "Its human shape was only ever clothing. It takes it off.",
    "It stops pretending to die.",
    "Bones break and set again, bigger.",
    "The Mark tears open. It has recognized its own.",
    "Something else finishes its scream,\nin another voice.",
  ]

  # The bosses that have a portrait in the game.
  FACES = {
    "Princess Frog" => "kaeru", "Hair Princess Rapunzel" => "lap", "Snow White" => "sira", "Little Mermaid" => "nin",
    "Ash-clad Princess Cinderella" => "sin", "La Belle" => "beru", "Leaf" => "ri-hu", "Demonbeast Mary Sue" => "ri-hu2",
    "Chaos Witch Dorothy" => "doro", "Witch Dorothy" => "doro", "Red Hood" => "aka", "Saint Catherine" => "kata",
    "Black Condemner Miranda" => "miranda", "Black Judge Baphomet" => "ba", "Soul Lady Elisabeth" => "eriza",
    "Torture Queen Elisabeth Bathory" => "eriza", "Cursed Brother Hansel" => "hen", "Cursed Sister Gretel" => "gure",
  }

  # Every boss: name | what's said of it | its gift from the start, at half HP
  # and at a fifth ("-" = none). A boss that isn't here gets its own from its name.
  KITS = <<'TEXT'
Statue of Heavenly Wing | that heaven forgot to call back | - | shell | gaze
Kraken | everything the harbor threw away | - | devour | relentless
Drake Helkaiser | who burned his own nest first | - | ember | relentless
Cursed Brother Hansel | who left a trail for anything to follow | - | feast | frenzy
Cursed Sister Gretel | who closed the oven door | - | dread | frenzy
Iron King | whose crown is nailed on | - | shell | thorns
Naked King | whom nobody dared to tell | - | frenzy | relentless
Hyena of Hunger | who has never once been full | - | feast | devour
Monster Behemoth | whom they fed until it was too late | - | devour | relentless
Knight in Armor | of whom there are many | - | shell | veil
Sacrificed Patrasche | the good dog of Elixir | - | dread | grave
Singing Bone | who sings with whatever is left of you | - | dirge | rot
Bandersnatch | frumious, and very pleased to meet you | - | veil | frenzy
Rotting Drake Helkaiser | who got up again | - | rot | grave
Undead Drake Helkaiser | who doesn't know how to stop | - | rot | grave
Princess Frog | three hundred and forty-six princes later | - | feast | rot
Hair Princess Rapunzel | who keeps a lamp in the window | - | thorns | relentless
Little Mermaid | who drowned a country for one man | - | rot | feast
Snow White | the fairest thing that ever froze | - | gaze | thorns
Pumpkin Carriage | that never came back at midnight | - | devour | ember
Demon Queen Cinderella | who swept up after the feast | - | gaze | relentless
Ash-clad Princess Cinderella | of the last glass slipper | - | veil | ember
One Who Observes | and has seen how this ends | gaze | veil | frenzy
Pied Piper of Elixir | who was never paid | - | dirge | rot
Hare Knight L-Mi'raj | who hears you coming | - | veil | frenzy
Tortoise Knight Adaman | who takes his time | - | shell | thorns
Silent Donkey | of the band that nobody dared to boo | - | shell | -
Murderous Dog | of the band that nobody dared to boo | - | frenzy | -
Mesmerizing Cat | of the band that nobody dared to boo | - | veil | -
Noble Chicken | of the band that nobody dared to boo | - | ember | -
Ugly Duckling | who only knows the war | - | relentless | frenzy
The Beanstalk Jack | planted by his mother | - | feast | thorns
Peter Pan | who comes for children that stay up late | - | veil | dread
King Sinbad | who ran out of shore | - | dread | relentless
Jinn Aladdin | who wished for this | - | shell | ember
Donkey King | whose barber talked | - | dirge | frenzy
Iron Hans | whom a prince let out | - | thorns | shell
Beast Adam | who was somebody's prince | - | frenzy | relentless
La Belle | who stayed with the beast | - | veil | dread
Little Match Girl | who only wanted to be warm | - | ember | dirge
Heartless Tin Man | who learned his trade from a witch | - | shell | -
Cowardly Lion | who learned his trade from a witch | - | veil | -
Moronic Scarecrow | who learned his trade from a witch | - | gaze | -
Demonbeast Hero | who also refused to lie down | - | mirror | grave
Leaf | who is only a fairy, isn't she | - | veil | gaze
Chaos Witch Dorothy | who found no road home | - | ember | gaze
Witch Dorothy | who won't go easy on you | - | veil | -
Red Hood | who went looking for the wolf | - | veil | mirror
Poro | the wolf she found | - | feast | frenzy
Blacksmith Rops | who made the thing you hit him with | - | thorns | relentless
Prayer Master | who forged you | mirror | shell | relentless
Knight of the Sun Apollo | sworn to a light that went out | - | ember | grave
Knight of the Wind Boreas | who lost the bet | - | veil | grave
Lamia | who sold matches | - | gaze | -
Black Vanguard Lindamea | the first scythe of the Black Trial | - | dread | relentless
Black Arbiter Hein | who weighs what's left of you | - | rot | dread
Black Condemner Miranda | who is looking for one good fight | mirror | relentless | -
Black Chaplain Ezwald | who absolved everybody but himself | - | rot | dirge
Marionette Boy Pinocchio | who took himself apart to look | - | thorns | gaze
Saint's Guardian Ox | who has never left her side | - | shell | -
Saint's Guardian Belior | who has never left her side | - | rot | -
Saint Catherine | whom the wheel refused | - | shell | gaze
Guardian Chameleon | keeper of a stair nobody climbs | - | veil | dread
Trashlord Kraken | who kept everything you threw away | - | devour | rot
Soul Lady Elisabeth | who collects | - | feast | gaze
Wandering Knight Izu | who ran away from a crown | mirror | veil | relentless
Golden Goose | who grew tired of giving | - | thorns | ember
Lewd Demonbeast Victoria | who would do anything for her master | - | dread | feast
Holy Beast Jeanne d'Arc | who called, and was answered | - | ember | relentless
Torture Queen Elisabeth Bathory | who keeps the key herself | - | feast | thorns
Mary Sue | whose story this is | - | gaze | dread
Demonbeast Mary Sue | whose story this is | - | dirge | ember
God of Creation Mary Sue | who is tired of being asked | - | gaze | relentless
Black Judge Baphomet | who passes sentence | - | gaze | dread
Black Goat Baphomet | under whom the trial sits | - | dirge | shell
Shadowmoon Knight Oentius | who always picks the winning side | mirror | veil | relentless
Black Drake Caramille | whose shadow has wings of its own | - | dread | ember
Black Goat of the Woods With a Thousand Young | who was here before the sun | - | rot | devour
Sinner Wilt | who was only ever afraid | - | ember | frenzy
Demonbeast Wilt | who isn't afraid anymore | - | frenzy | relentless
Clock Croc | who swallowed the hour | - | dirge | relentless
Nameless Demon | that would like to borrow yours | - | mirror | ember
Divine Mistake Lilith | the first draft | - | rot | grave
Beloved White Dragon Shirasu | whom somebody loved | - | shell | gaze
Foolish Prince | who was promised she'd wake | - | mirror | grave
Lord of Corruption | who has stopped pretending | - | rot | dirge
Jabberwock | with eyes of flame | - | ember | frenzy
Lust Demon Satyr | with a scythe behind his back | - | veil | frenzy
Vampire | who doesn't miss the sun | - | feast | veil
Familiar | made of straw and spite | - | - | -
Unborn Child | that was never given a name | - | - | -
TEXT
  # Gifts for bosses without a line above.
  SPARE = [[:frenzy, :relentless], [:rot, :thorns], [:shell, :ember], [:feast, :dread]]

  # What a gift is, and what beats it.
  TRAITS = {
    :mirror     => ["It moves the way you move. It's learning.", "Each answer in a row leaves you less time for the next.", "Miss one on purpose, and it forgets."],
    :frenzy     => ["Pain has stopped meaning anything to it.", "It hits harder with every turn, until you break it."],
    :shell      => ["Iron grows over its wounds.", "Hardly anything gets through until you break its posture."],
    :veil       => ["Its outline comes loose from the dark.", "Half of your blows miss, until you answer one of its own."],
    :thorns     => ["Black thorns push out through its skin.", "Hitting it hurts you, unless its posture is broken."],
    :grave      => ["You killed it. You're sure that you killed it.", "It gets up again. Only once."],
    :dirge      => ["Far away, a bell begins to count.", "On the fourth toll everyone pays.", "Break it, and the count begins anew."],
    :ember      => ["The air itself catches fire.", "Everyone burns whenever it acts. Make it quick."],
    :gaze       => ["An eye opens, somewhere it shouldn't be.", "Every other turn it sees you: red, and far stronger.", "Dodge that one, whatever else you do."],
    :devour     => ["Its mouth opens further than its head.", "It swallows a companion. Break it, and they come out."],
    :relentless => ["It has stopped breathing. It doesn't need to anymore.", "It acts twice as often. Don't drink. Break it first."],
    :feast      => ["It licks your blood off its hands, and its wounds close.", "What it takes from you heals it. Let nothing through."],
    :rot        => ["Everything around it begins to spoil.", "Healing does half as much, until its posture is broken."],
    :dread      => ["Your knees know something that you don't.", "A blow you don't answer empties your gauge."],
  }

  TEACH_WHITE = ["\\C[10]A white ring is closing in on it.\\C[0]", "Press \\C[10]Confirm\\C[0] at the moment it closes, and your", "iron meets its iron. Too early is worse than not at all."]
  TEACH_RED   = ["\\C[10]A red ring. No iron stops this one.\\C[0]", "Press \\C[10]Cancel\\C[0] at the moment it closes, and you", "won't be there anymore."]

  # The hunters. After "~": before the fight. Then what they say the first,
  # second and third time, as they leave (twice), at half HP, and at the end.
  HUNTERS = <<'TEXT'
@ knight
~ Iron on stone, slow, behind you. It stops when you stop.
「Ah. Another one with something heavy to carry.
 I had a name once. I sold it for this armor.
 Let me hear yours. I'd like to remember how it feels.」

「There you are. I kept saying your name on the road,
 so as not to lose it. It's wearing thin already.」

「No more talking. I've forgotten the words.
 Only yours is left. Give it here.」

「Good…… You hit like someone who's still someone.
 I'll want this again.」

「The plate is cracked. Something's getting in.
 ……Is that the wind? Is that what it feels like?」

「Strike properly! There's a man in here!
 There was a man in here!」

He falls the way an empty suit of armor falls.
「……Tomas. It was Tomas.」
The name stays in the air a while. Then nobody has it.

@ nun
~ Far away between the trees, a small, steady light.
「Oh, you poor thing. In the dark, all by yourself.
 Come here. I'll light you. It only hurts until you
 stop being you.」

「I lit a candle for you every night since we met.
 They all burned black. Isn't that sweet?」

「I'm nearly down to the wick, dear.
 Let's go out together.」

「So much wind in you…… I'll come back with a glass.」

「Not yet, not yet. There's still a finger's breadth left.」

「Do you see them now? All the ones around you?
 I told you. I only ever wanted them to be seen.」

She burns down to the floor, quite calmly.
「It's dark……oh. ……Oh, it's lovely……」
The wick is still warm.

@ hound
~ The birds are quiet. Something is running in circles
~ around you, and the circles are getting smaller.
It was a man's best friend once. You can still see
where the collar was. It doesn't growl. It weeps.

It has slept in your tracks. It knows how you smell
when you're afraid, and it wags its tail.

It limps, and it comes anyway.
It doesn't know how to do anything else.

It shakes itself, looks at you for a long moment,
and is gone between two breaths.

It drags its leg into the dark. Then it turns around,
as if to see whether you're coming along.

There's nothing left on it that was ever a dog.
It lets go of its own leash.

It lays its head on your boot, and that is that.
The collar has a name on it, scratched out from inside.

@ ringer
~ A bell, very far away, counts to three.
「Nine thousand and four. Nine thousand and five.
 You weren't on my list. Hold still, please.
 I hate an open account.」

「You again. I had to start over because of you.
 From one. Do you know how long that takes?」

「I've rung for kings. I've rung for whole towns.
 I'll ring for you, and then I'll have silence.」

「The rope has slipped. A moment, please.」

「I've lost count. I have never lost count.」

「Listen. Listen! That isn't my bell!
 Who is ringing? WHO IS RINGING FOR ME?」

「……One.」
The bell breaks before it can say anything else.

@ guest
~ Nothing runs. Nothing sings. Somebody is walking
~ toward you, dragging a great piece of iron.
「So you read them. All of them?
 Then you know how it goes from here.
 White, then red. I taught you myself.」

「I told them you'd come. I told them you'd be tired.
 The chair is still warm. I only just got up.」

「Once more, then. I've time. There's nothing here
 but time, and plates.」

「……」

「……」

「You're better than I was. Is that what
 I sounded like? All that struggling?
 ……God, it was a beautiful noise.」

He puts the iron down. He looks at his empty hand
for a long time, opens it, and closes it.
「I'd forgotten…that you can just…put it down……」
Somewhere, a chair is pushed back from a table.
TEXT

  INTRO = [
    ["At noon, the sun went out."],
    ["Something behind it leaned down, counted the living,",
     "and set its \\C[10]Mark\\C[0] on you.",
     "It doesn't heal. It burns when they are near."],
    ["Every kill feeds the dark, and the sun sinks further.",
     "Rest at a fire, and it climbs back.",
     "Let it go out, and the \\C[10]Feast\\C[0] begins."],
    ["You still have your iron, and you're still on your feet.",
     "Everything you need to know is under \\C[10]The Mark\\C[0],",
     "in the menu."],
    ["Keep struggling."],
  ]

  # At a bonfire, one after the other, when the sun was more than half gone.
  # The last one ends in a choice.
  DREAMS = [
    ["You dream of a hill, and a road, and people on it",
     "whose names you knew. You count them.",
     "There is always one too many."],
    ["You dream of a black dog asleep across your legs.",
     "It weighs as much as you do.",
     "When you wake, the grass is still pressed flat."],
    ["You dream that you put the sword down.",
     "Your hand stays closed around it anyway."],
    ["The black dog again. It doesn't bite.",
     "It only wants to know what you're waiting for."],
    ["In the dream, someone sews the Mark shut.",
     "It opens on the other side, and looks around."],
    ["The dog has brought you something in its mouth,",
     "and lays it at your feet, wagging. It's a hand.",
     "You know the ring on it. You tell him he's a good dog."],
    ["You dream you're a guest at the Feast.",
     "They are polite. They've kept your chair warm.",
     "You wake up hungry."],
    ["You're running on four legs, and nothing hurts.",
     "It's the best night of your life.",
     "In the morning there's fur between your teeth."],
    ["You dream of the sun as it was: small, and plain,",
     "and not looking at anybody."],
    ["The dog has grown. It has to lie down to fit under",
     "the sky. Around its neck is a chain,",
     "and the other end of the chain is around yours."],
    ["You don't dream. The fire burns low, the wind turns,",
     "and for one hour nothing in the world wants you dead.",
     "You'll remember this one the longest."],
    ["The dog sits down in front of you. It's very quiet.",
     "It takes the chain into its mouth and puts it",
     "into your hand."],
  ]
  DOG_ASKS    = ["\\C[10]It's waiting for you to decide.\\C[0]"]
  DOG_ANSWERS = ["Hold the chain", "Let it go"]
  DOG_AFTER   = [
    [["You wind the chain around your fist, once, twice.",
      "It cuts to the bone. The dog leans its head on your knee."],
     ["\\C[10]The beast is chained.\\C[0] Your rage is shorter, but costs",
      "no HP, doesn't leave you slow, and never starts by itself."]],
    [["You open your hand. The chain falls for a long time.",
      "The dog doesn't look back. After a while",
      "you understand that this is because it's you."],
     ["\\C[10]The beast is loose.\\C[0] Your rage is longer and stronger,",
      "burns more of your HP, and wakes sooner."]],
  ]

  FEAST = [
    ["The Mark splits open. They've smelled it."],
    ["The ground is moving. No. It's hands."],
    ["The singing stops. They're right behind you."],
    ["Something says your name with a mouth full of earth."],
    ["You count your own footsteps. There are too many."],
    ["The dark in front of you takes a breath."],
    ["Somebody has set a table on the road.", "You're not late. They've only been waiting."],
    ["It has your companions' voices. It hasn't learned", "which one belongs to whom."],
  ]

  # Carved into the ground, in the order in which you find them.
  STONES = <<'TEXT'
To whoever comes after me:
rest before the sun is gone, not after.

White, strike it aside. Red, get out of the way.
I lost two fingers learning the difference.

The iron isn't too heavy.
You're only holding it as if you could put it down.

They come for the Mark, not for you.
I don't know if that helps. It helped me once.

I had four with me when I came down this road.
I'll write their names further on. Not yet.

Don't drink the flask when you're scared.
Drink it when you're hurt. It took me a year.

Something shouted my name last night,
very politely. I put out the fire.

A thing that bends will break. Keep hitting.
When it goes down on one knee, don't admire it.

There's a knight on this road who sold his name.
He'll ask for yours. Don't tell him you miss it.

Three left.

Bosses are only animals with a reason.
Find the reason and wait for it to repeat.

Whoever finds this: the honey in the tree is safe.
The tree isn't.

I dream of a dog.

If you've just been hit, hit back at once.
The body forgives quickly. It just doesn't forgive late.

I met a nun with a candle. She was kind.
That's the worst I can say about her.

Two left. The other one walked into the dark
as if somebody had called him in for supper.

You'll be told that this is fate.
Ask them who's selling it.

The bell means you've stood in one place too long.
It doesn't ring for the living. Move.

I tried to scrape off the Mark with a knife.
There's another one underneath.

Trying the left road. If you're reading this,
the left road was wrong.

I talk to the sword now. It's a better listener
than the four were. It never says "let's go home".

One left. We don't speak. We share a fire,
and each of us sleeps with one eye on the other.

The dog in the dream was closer.
It has my eyes. Or I've got his.

She asked me to do it before they came for her.
I'm writing it here because I can't say it.

None left.

For a while I thought the rage was mine.
Then it asked me where I'd like to go.

I can hear the Feast from here. It isn't screams.
It's plates.

Rest. I mean it. You, reading this.
Nobody ever told me to.

I hunted the thing that hunts me. It's fast, it's grey,
and it only wants somebody to hold the chain.

Today I didn't fall once. I looked for someone to tell.

They leave a chair free. I counted.
Every night there's one more guest, and still one chair.

I know what the eclipse is now.
It isn't the sun going out. It's something leaning in.

I've stopped getting up angry. I just get up.
That frightens me more.

I found my own name carved here, in my own hand.
I've never been on this road.

You're close behind me. I can hear your iron.
It sounds just like mine.

They offered me the chair.
They were very polite about it.

If you meet me further on, don't talk to me.
Don't let me talk to you. White, then red. You know how.

I sat down. Only for a moment. Only to rest my legs.

It's warm here. The company is good.
They've asked me who else is coming.

I told them about you.
TEXT

  # At bonfires. "@ face", "@ face#2" or "@ face+face": who has to be with you.
  # [face] in front of a box: who says it. [-]: nobody.
  CAMPS = <<'TEXT'
@ ri-hu
「You were talking in your sleep. You said
 "not yet" eleven times. I counted.
 Who were you saying it to?」

「……It's okay. You don't have to tell me.
 I'll just sit here and say "yes, now"
 every time. Maybe it will listen.」

@ ri-hu#2
「When the sun was still big I used to nap
 in the grass and not dream anything.
 I didn't know that was a thing you
 could lose.」

@ gu-su
「I've worked out what you owe me.
 Lamps, oil, one coat, two frights that
 took years off me.」

[-]
She holds the paper over the fire
until it catches.

「There. Business is bad. Eat something.」

@ gu-su#2
「A soldier once paid me to hide him. When
 they came, I looked at the coin, and
 I looked at him. I still have the coin.」

「I've never been able to spend it.
 So don't thank me for staying.
 I'm not being nice. I'm paying.」

@ jnnu
「In every camp I ever slept in, someone
 was singing by the second night. We've
 been out here for weeks, and nobody's
 even humming.」

[-]
She thinks about it for a while. Then
she hums something, badly. Nothing comes
out of the dark. For once it only listens.

@ jnnu#2
「May I see your sword? ……It's not a sword.
 A sword is made to be beautiful as well,
 so that we forget what it's for.」

「This one doesn't let you forget.
 I think I respect it more than mine.」

@ doro
「Hold out your hand. No, the other one.
 ……It's spread to the wrist.」

「I could cut above it. I've done the sums.
 It would only start again on whatever you
 have left. So keep the hand.
 You seem attached to it.」

@ doro#2
「I've lived long enough to see four ages
 end. There's always one idiot with
 a sword who won't lie down.」

「In my notes I call him "the error". Every
 time I do the calculation without him, it
 comes out clean. And then the world's
 gone.」

@ miranda
「You don't sleep…… I don't sleep……
 We could take turns not sleeping……」

[-]
It turns out to be the best rest
you've had in weeks.

@ miranda#2
「When I swing, it's quiet in my head……
 When you swing, it gets loud in yours.
 I can hear it from here……」

「You should ask it what it wants……
 Mine only ever wanted company……」

@ biku
「Forgive me, Master. I threw out the old
 bandages. All of them. There was a pile
 as high as the table.」

「I've cooked instead. It's burned on one
 side and raw on the other. I haven't
 cooked for anybody living in some time.」

[-]
You eat all of it.
She pretends not to have watched.

@ biku#2
「My mother used to say you can tell a man
 by how he puts down his boots.」

「Yours stand by the door, side by side,
 pointing out. You aren't a guest here,
 Master. You could let them fall over.」

@ kata
「I prayed for you today. I hope you don't
 mind. I know you don't ask for things.」

「I didn't ask for you to win. I asked that
 there be somebody next to you when it
 stops mattering.」

@ kata#2
「Does it shame you, the rage? ……There's
 a psalm for it. There are more of those
 than people like to admit.」

「David wrote them, and he was called
 a man after God's own heart. So sit
 up straight.」

@ eruma
「\n[1], tell Elma a story. Not one with
 a wolf. Not one with a witch.
 ……Not one with an oven.」

[-]
You think for a long time. In the end you
tell her about a man who walked to the sea,
looked at it, and went home again.

「That was a good one. Nobody got eaten.」

@ eruma#2
[-]
She's put something into your hand.
A match, bent in the middle.

「It doesn't work. But if you hold it,
 you can pretend you're about to.」

@ aka
「You left food out again. You think I don't
 see? You put it where the dark starts,
 and in the morning it's gone.」

「……What did you name it?」

@ aka#2
「Everyone wants to be the hunter in the
 story. Comes in at the end, cuts, goes
 home. Nobody asks what he dreams about.」

「Poro asked. Poro is a better person
 than most people.」

@ kaeru
「My prince, you're not allowed to croak.
 Only I'm allowed to croak.
 ……Please laugh. I practiced that.」

@ lap
「From my tower the dark looked like
 a carpet someone would have to clean.
 From down here it has knees.」

「Sit closer. That's not a request.
 It isn't fear either!」

@ sira
「You bleed……so warm…… It melts a little
 hole in the snow……every time……」

「I could follow you……anywhere……
 like that……」

@ nin
「On the sea floor it's always this dark♡
 One learns to be the thing with
 the little light, and to wait.」

「Something out there has a little light
 as well, boy. Don't swim to it.」

@ sin
「I swept ashes for years. I know every
 kind. Wood. Bone. Letters.」

「These are none of those. This is what's
 left of an afternoon. ……Hand me
 the broom.」

@ beru
「I once lived in a house where the candles
 lit themselves. It was a curse, and
 I complained about it every day.」

「I would like you to know that I'm
 not complaining now.」

@ eriza
「You've kept me alive once more, sir undead.
 I'm afraid I've become used to it.」

「One should never become used to anything.
 It's how they get in.」

@ jnnu+kata
[kata] 「You still wear the burned gauntlet.」

[jnnu] 「You still wear the piece of the wheel.」

[-]
They look at each other, and then both of
them start laughing, and can't stop.

@ doro+gu-su
[gu-su] 「So what would it cost, a little sun?
 Just a small one. For the wagon.」

[doro] 「Your life, everybody else's,
 and about three days.」

[gu-su] 「……And without the three days?」

@ biku+eruma
[biku] 「Hold still, please, your collar is
 crooked. There. ……Were you always
 this cold, little one?」

[eruma] 「Elma isn't cold now.」

[-]
Nobody says anything for a while.
The fire sounds almost like a house.

@ miranda+jnnu
[miranda] 「You fight for something……
 It slows your arm……」

[jnnu] 「It also gets me up in the morning.」

[miranda] 「……Hm. Mornings……」

@ ri-hu+aka
[ri-hu] 「You can borrow my wings, if you like.
 They don't come off, so you'd have
 to borrow all of me.」

[aka] 「……I'll carry you, then.
 It comes to the same thing.」

@ doro+kata
[doro] 「Your God and I have never been
 introduced.」

[kata] 「I know. He mentions it.」

@ gu-su+biku
[biku] 「Miss Goose. The silver spoons.」

[gu-su] 「What about them?」

[biku] 「There were twelve.」

[gu-su] 「……It's dark. Things get lost.」

[-]
A spoon is put back on the table. Then,
after a long silence, another one.
TEXT

  # What a companion says at the next bonfire after you've offered them. * = the others.
  OFFERED = <<'TEXT'
@ ri-hu
「I was the Mark's for a bit, wasn't I?
 It's like being a leaf in a river.
 You don't get to steer.」

「You looked away when you did it.
 I'm glad. I'd have waved.」

@ gu-su
「You sold me.」

[-]
She doesn't sound angry. She sounds
like someone checking a sum.

「What did you get for me? Half? ……Hm.
 I'd have held out for more.」

@ jnnu
「I've died for a king, and for a country,
 and neither ever looked at me afterward.
 You're looking at me.」

「Don't make a habit of it, Sir \n[1].
 But I'd have said yes, if you'd asked.」

@ doro
「So that's what it's like in there.
 I took notes. Don't ever read them.」

「Next time, warn me. A second would do.
 I'd like to finish my sentence.」

@ miranda
「You gave me away……」

「……It had no face, and I cut it anyway……
 I liked it…… Don't tell anyone.」

@ biku
「You needn't explain, Master. It's what
 I'm for.」

[-]
She pours your tea. Her hand is perfectly
steady, and she's filled the cup until it
runs over, and she hasn't noticed.

@ kata
「I forgive you. Don't argue. It's not up
 to you.」

「But you have to look at it, \n[1].
 Not at me. At what you were
 when you did it.」

@ eruma
「Elma was in a dark place. There were
 lots of chairs.」

「Elma said no thank you, and came back.
 ……Not again, okay, \n[1]?」

@ aka
「So you're a wolf after all.」

「……Fine. I knew that. Poro says
 I like wolves.」

@ *
「You offered me to that thing.」

「I came back. I don't know why it let me.
 Don't thank me, and don't say
 you're sorry. Just win.」
TEXT

  # Said once by the people it's about, when it's true: a hunter is dead,
  # you've died 3 times, struck 15 deathblows, read 8 stones, offered someone.
  NEWS = <<'TEXT'
@ ri-hu | slain
「The one that was following us stopped.
 You did that? You made it stop?
 ……I heard it say thank you.」

@ gu-su | slain
「I heard about you and that hunter.
 I've already sold the story twice.
 In mine, you're taller.」

@ jnnu | slain
「You buried it? The thing that hunted
 you? ……Then I was right about you.」

@ doro | slain
「One of them's dead. That's not possible,
 by the way. I've checked. Twice.
 Keep doing it.」

@ biku | slain
「There's one set of footprints less around
 the house, Master. I slept until seven.」

@ 祈り主 | slain
「You killed one of the ones that hunt? Listen well:
 they were all like you, once. That's not a warning.
 That's me being proud, damn it.」

@ 心折れた勇者 | slain
「You turned around. They were behind you,
 and you turned around…… All these years,
 and I never once thought of that.」

@ 黒の審判者ハイン | slain
「One of the hunters is dead, and nobody billed me.
 Amateur work. Very good amateur work, kekeke.」

@ 呪術師ケト | slain
「There's a new one in the ground tonight, and he's
 snoring. Snoring! First sleep he's had in centuries.
 That was kind of you, friend.」

@ ri-hu | falls
「You died again, didn't you? You smell
 of outside. ……One of these days, come
 back a little bit happier, okay?」

@ biku | falls
「I've stopped putting out black, Master.
 You were always back before I'd
 finished with the buttons.」

@ 鍛冶屋ロプス | falls
「You die much. Sword not die once. Learn from it.」

@ 祈り主 | falls
「You're thinner. Every time they tear you up, something
 stays behind out there. Go and get it back.」

@ 名も無き商人 | falls
「I keep a tally of you on the wagon. Not to be cruel.
 It's the only line that keeps going.」

@ gu-su | falls
「I sold your boots while you were dead.
 ……I bought them back. At a loss.
 Never mention this.」

@ kata | falls
「I've said your prayer so many times that
 I've started using it for a lullaby.」

@ jnnu | blows
「I watched you break its guard and finish
 it. No anger in it. It was almost
 like prayer.」

@ miranda | blows
「The way you wait…… Then all the weight
 at once…… Do it again……」

@ 兎騎士ルミラージ | blows
「I heard that last one from across the valley. First the
 crack, then nothing. I like the nothing.」

@ 亀騎士アダマン | blows
「You wait until they kneel. Oh, we ARE alike.
 ……Why, whatever is that look for? Hahaha.」

@ 放浪騎士イズ | stones
「So you've been reading them too. I followed them for
 a year. The hand never shakes, do you see? Not even
 where it should.」

@ doro | stones
「Those carvings. I dated the oldest one.
 It's from next winter. I haven't slept.」

@ 教戒師エズワルド | stones
「There's scripture, and there's what people scratch
 into the ground with a nail. I know which one I'd swear
 on these days.」

@ aka | stones
「Poro found another stone with words.
 He won't step on it. He says somebody's
 still talking.」

@ ri-hu | gave
「There's one empty place by the fire that
 isn't empty. She's sitting there. But
 she looks at you differently now.」

@ 祈り主 | gave
「I felt that. You fed it one of your own.
 ……I'm not the one who gets to judge you. But I can
 tell you that they all start with "just this once".」

@ 心折れた勇者 | gave
「You gave one of them away to live? ……Sit down.
 Sit down here next to me. No, I'm not judging.
 I've just been waiting for company.」
TEXT
  NEWS_WHEN = { "slain" => [:@eclipse_last_slain, 1], "falls" => [:@eclipse_falls, 3], "blows" => [:@eclipse_deathblows, 15],
                "stones" => [:@eclipse_stones, 8], "gave" => [:@eclipse_offerings, 1] }

  # The name of a place as the game shows it | what's said of it
  PLACES = <<'TEXT'
Fort Ivern | Its last watch never came down
Holy Forest | Where the light still holds
Path to Lower Layer | The stairs were not built for going up
Forest of Abandoned | They were told to wait here
Witch's House | She has read about you
Red Hood's House | The path ends at the door
Sewers | Everything the city didn't want to see
Warehouse | Nobody came to collect
Rotten Burg | The market is still open
Old Rotten Burg | It was rotten when it was new
House of Truth | One lie per room
Match Shop | It smells of phosphorus and hair
Behemoth Ranch | Three brothers. One fence.
Bremen House | The audience never left
Jacob's Disused Mine | They dug until something dug back
Valley Checkpoint | Nothing to declare but your sins
Underpass | Mind who's walking above
Snow White Castle | Every mirror in it is turned to the wall
Basement | The only warm room, once
Helsa Desert | The sun left its bones here
Garden of Snow | Nothing grows, so nothing dies
Rabbit Hole | You've been falling for some time
Graveyard Town Elixir | The dead pay rent
Cathedral | He's not in at the moment
Gothel's Tower | No door, one window, a long wait
The Summit | From up here you can see who isn't coming
Skeleton Maze Entrance | They were looking for the way out too
Skeleton Maze | Turn left. Everybody did.
Empty Beach | The tide went out and thought better of it
Underwater City Atlantica | It sank politely, all lamps lit
Inside Mermaid | It's breathing
Hotel Poseidon | Rooms by the hour, or for good
Great Wilhelm Bridge | Halfway across, the other side moves
The Secret Garden | Two men wanted it. It wanted both.
Tainted Bog | It keeps what it's given
Wonderland | Late, late, too late
Observed River | Don't wave back
Garden of Grief | Water it daily
The Lost Empire | The table is laid
Backyard | Where they put the ashes
Path of Dreams | Other people's
Ash-Clad Stairway | She swept every step of it
Queen's Chamber | You are expected
Dungeon | Knock, in case someone's still in
Alice's Library | All the endings are missing
Kill | It asks so little of you
Gathering of Black Souls | You'll know some of the faces
End of the Journey | It was here all along
Finished Tea Party | One chair too many
Sea of Trash | Things float up, if you wait
Abandoned Tent | The fire was still warm. Yesterday.
Trial Battle | No one is watching. No one.
Subterranean Land K'n-Yan | The sky down here was always black
Entrance into Darkness | Leave the lamp. It only helps them.
Black Court | The verdict came first
Succubus Church | They pray for something else here
Forest of Sabbath | The trees stand in a circle around you
Riverside Bank | Someone is waiting for the ferry
Bedroom | Look under it
Her Room | She asked you not to
For My Dear Girl | Too late
TEXT

  # What a keepsake is called, does and costs, and what's said of it.
  KEEPSAKES = {
    :splinter   => ["Splinter of the Slab", "Your blows do 25% more. Blows against you do 15% more.", "\"It broke off in something that didn't.\""],
    :thumb      => ["Hangman's Thumb", "A deathblow heals 15% of your HP. You hurt posture 20% less.", "\"He could tell a man's weight by looking.\""],
    :eyelid     => ["Sewn Eyelid", "You hurt posture 30% more. Your defenses are 10% lower.", "\"She wanted to stop seeing it. It sees for her.\""],
    :match      => ["Unlit Match", "The sun goes out four fights later. A bonfire gives one flask less.", "\"Not yet. When it's really, really dark.\""],
    :thread     => ["Red Thread", "6% stronger for each companion with you. You can't offer them.", "\"It holds as long as nobody pulls.\""],
    :feather    => ["Crow's Feather", "A dodge fills over half of your gauge. Max HP is 10% lower.", "\"They're not waiting for you to die. They're betting.\""],
    :nail       => ["Coffin Nail", "One hit wins back all the HP you can win back. You heal 30% less.", "\"From the inside.\""],
    :coin       => ["Dead Man's Coin", "30% more Souls. Each death counts twice toward hollowing.", "\"One for each eye. He only had the one.\""],
    :gorget     => ["Nameless Gorget", "Once a fight, a killing blow leaves you 1 HP. You heal 25% less.", "\"On the inside, scratched out: a name. T, o, m.\""],
    :wick       => ["The Nun's Wick", "Half as many ailments. Enemies see you from further away.", "\"Still warm. It would so like to be lit.\""],
    :collar     => ["The Hound's Collar", "Rage fills half again as fast, and takes over at half your HP.", "\"It fits you.\""],
    :clapper    => ["Silent Clapper", "More time to answer an attack. A wrong answer hurts far more.", "\"Nine thousand and six.\""],
    :invitation => ["The Invitation", "Fights at the Feast pay double Souls. They come twice as often.", "\"No date. No signature. Your name, in your own hand.\""],
  }
  DEEDS = {
    :splinter => "Beat a boss.", :thumb => "Strike 20 deathblows.", :eyelid => "Answer 60 attacks.", :match => "Win 5 fights during the Feast.",
    :thread => "Sit at 5 bonfires with companions who have something to say.", :feather => "Read 5 carved stones.",
    :nail => "Read 15 carved stones.", :coin => "Read 28 carved stones.",
    :gorget => "Somebody who hunts you has it.", :wick => "Somebody who hunts you has it.", :collar => "Somebody who hunts you has it.",
    :clapper => "Somebody who hunts you has it.", :invitation => "The last one who hunts you has it."
  }

  # The pages of The Mark. RULES has every setting: its name, and what it does.
  PAGES = {
    :keepsakes => "What you took from others, or were given. Each gives something\nand costs something. Confirm to wear it, near a bonfire.",
    :hunt      => "Who hunts you, and what you've done so far.",
    :rules     => "Every part of The Eclipse can be switched off here.\nKept in this save.",
    :guide     => "How all of this works, in short.",
  }
  RULES = {
    :LEVEL      => ["Partial: hard. Total: much harder. Black sun: cruel.", "Confirm to change. It counts from the next fight on."],
    :TIMING     => ["Deflect and dodge", "A ring closes in when something strikes at you.", "Off: no ring, and enemies' attack is a little lower."],
    :POSTURE    => ["Posture and deathblows", "Hits and deflections wear enemies down until they break."],
    :REGAIN     => ["Taking back HP", "Hitting back wins back some of what a blow took."],
    :RAGE       => ["Rage", "The Rage command, and the beast that takes over by itself."],
    :OFFERING   => ["The Offering", "A companion can go in your place when you fall."],
    :BOSSES     => ["Bosses' gifts", "Bosses change at half HP and again near the end."],
    :HUNTERS    => ["Hunters", "Five who come for you during the Feast."],
    :ECLIPSED   => ["Eclipsed enemies", "Some normal enemies are far tougher and worth double."],
    :NO_WAITING => ["No waiting", "Enemies' gauges fill slowly while you choose."],
    :SUN        => ["The sun", "Winning makes enemies stronger until you rest."],
    :FEAST      => ["The Feast", "Attacks out of nowhere while the sun is gone."],
    :MARK       => ["The Mark", "Enemies go for you first. It glows when one is near."],
    :KEEPSAKES  => ["Keepsakes", "Off: the ones you wear do nothing, good or bad."],
    :STONES     => ["Carved stones", "Words on the ground, with Souls under them."],
    :HEALING    => ["Weaker healing", "And bonfires fill only part of your flasks."],
    :AILMENTS   => ["Worse ailments", "They hit more often and last longer."],
    :HUNT       => ["Keener enemies", "They notice you from further away and run faster."],
    :HOLLOWING  => ["Hollowing", "Each death takes max HP until you get it back."],
    :SOULS      => ["Scarce souls", "Fewer Souls, higher prices, and running costs a tenth."],
    :WORDS      => ["New texts", "Dialogue, dreams, scenes at bonfires, item texts."],
    :DARKNESS   => ["Darkness", "The dark around you on the map."],
    :LOOK       => ["The look", "Colors, ash, lights, eyes, cards, the black sun."],
    :BLOOD      => ["Blood", "Slashes, sparks, spatter and red edges."],
    :MUSIC      => ["Low music", "The music sinks. It changes with the next piece."],
    :SAVE_AT_BONFIRES => ["Save only at bonfires", "You can only save next to a bonfire."],
  }
  GUIDE = [
    ["White ring", "A blade. Press Confirm just as the ring closes: it does less than", "a third, and hurts its posture. Right on time: no damage at all,", "and your own gauge fills."],
    ["Red ring", "Magic, attacks on everyone, and worse. Press Cancel just as it", "closes: you aren't hit at all."],
    ["Bad timing", "The wrong key or the wrong moment hurts more than doing", "nothing. If you aren't sure, do nothing."],
    ["Posture", "The bar under an enemy. Hits, critical hits and most of all", "deflections fill it. When it's full the enemy is broken: it can't act,", "and your next blow is a deathblow, two or three times as strong."],
    ["The orange part of your HP", "You can win it back by hitting something.", "Half of it is gone after each of your turns."],
    ["Bosses' gifts", "You're told what each one does as it begins.", "Most of them stop when you break the boss's posture."],
    ["The sun", "In the corner of the map. Each step makes enemies stronger and", "worth more. Rest at a bonfire to bring it back."],
    ["Hunters", "They only come while the sun is gone. They leave when they're", "badly hurt, and come back that way. The third time they stay."],
    ["Rage", "Fills as you hit, answer and get hit. At 100% it's a command.", "The dreams at bonfires decide what becomes of it."],
    ["Stones", "A red glow on the ground. Stand on it and press Confirm."],
    ["Keepsakes", "You wear two. Change them near a bonfire, on the first page."],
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

  class << self
    def on?; TheEclipse.on?(:WORDS); end

    # "= line" and what follows it: { line => [lines] }
    def rewritten
      @rewritten ||= Hash[REWRITTEN.split(/^= /).drop(1).map { |part| key, *lines = part.strip.split("\n").map { |l| l.rstrip }; [key, lines] }]
    end

    # "@ key" and what follows it: { key => [box, box] }
    def parts(text)
      Hash[text.split(/^@ /).drop(1).map { |part| key, rest = part.split("\n", 2); [key.strip, rest.strip.split(/\n\n+/).map { |b| b.split("\n") }] }]
    end

    # { name => [box, box, box] }, one of two sets by turns
    def talk(round = 0)
      @talk ||= [parts(TALK), parts(TALK2)]
      @talk[round % 2]
    end

    # Something new that this person has an opinion on, or nil.
    def news(key)
      @news ||= parts(NEWS)
      heard = $game_system.instance_variable_get(:@eclipse_heard) || []
      word = NEWS_WHEN.keys.find { |w| @news.key?("#{key} | #{w}") && !heard.include?("#{key} | #{w}") && TheEclipse.kept(NEWS_WHEN[w][0]) >= NEWS_WHEN[w][1] }
      return unless word
      $game_system.instance_variable_set(:@eclipse_heard, heard + ["#{key} | #{word}"])
      @news["#{key} | #{word}"][0]
    end

    def boss_line(enemy)
      return hunter(enemy.eclipse_hunter)[5] if enemy.eclipse_hunter
      @bosses ||= parts(BOSSES)
      (@bosses[enemy.enemy.name] || [OTHERS[rand(OTHERS.size)].split("\n")])[0]
    end

    # A box in parts: [[is it said?, lines], ...]. Said is from 「 to 」.
    def spoken(lines)
      open = false
      lines.inject([]) do |parts, l|
        said = open || l.start_with?("「")
        parts.empty? || parts.last[0] != said ? parts << [said, [l]] : parts.last[1] << l
        open = said && !l.end_with?("」")
        parts
      end
    end

    # [title, first gift, at half HP, at a fifth]
    def kit(name)
      @kits ||= Hash[KITS.split("\n").map { |l| n, title, *gifts = l.split("|").map { |x| x.strip }; [n, [title] + gifts.map { |g| g == "-" ? nil : g.to_sym }] }]
      @kits[name] || ["whom nobody has named yet", nil] + SPARE[name.to_s.size % SPARE.size]
    end

    def trait(id); TRAITS[id]; end

    def hunter(id)
      @hunters ||= parts(HUNTERS)
      @near ||= Hash[@hunters.map { |k, boxes| [k, boxes[0].select { |l| l.start_with?("~") }.map { |l| l[2..-1] }] }]
      @said ||= Hash[@hunters.map { |k, boxes| [k, boxes.map { |b| b.reject { |l| l.start_with?("~") } }] }]
      @said[id.to_s]
    end

    def hunter_near(id); hunter(id); @near[id.to_s]; end

    def stones; @stones ||= STONES.strip.split(/\n\n+/).map { |b| b.split("\n") }; end

    def camps;   @camps ||= scenes(CAMPS);     end
    def offered(face); @offered ||= scenes(OFFERED); @offered[face] || @offered["*"]; end

    # { key => [[face or nil, lines]] }
    def scenes(text)
      Hash[parts(text).map { |k, boxes|
        [k, boxes.map { |b|
          next [nil, b] unless b[0] =~ /\A\[([^\]]+)\]\s*(.*)/
          face, first = $1, $2
          [face, (first.empty? ? [] : [first]) + b.drop(1)]
        }]
      }]
    end

    def place(area)
      @places ||= Hash[PLACES.split("\n").map { |l| l.split("|").map { |x| x.strip } }]
      @places[area] || ["The dark got here before you", "You aren't the first one to come through", "Nothing here is sleeping"][area.size % 3]
    end

    def keepsake(id); KEEPSAKES[id]; end
    def deed(id); DEEDS[id]; end

    # What's said instead of a message that starts with this line, or nil.
    def instead(line, map, event)
      line = line.to_s.rstrip
      rewritten["#{map}:#{event} #{line}"] || rewritten[line]
    end

    # One of the big messages. They're centered with wide spaces in front, so
    # those change with the length.
    def big(line)
      from, to = BIG.find { |k, _| line.include?(k) }
      return nil unless from
      more = (to.size - from.size) / 4
      pad  = line[/\A　*/].size
      line.sub(/\A　*/, "　" * [pad - more, 0].max).sub(from, to)
    end

    # The battle words are the game's own texts, so they're swapped in place
    # and put back when the mod is switched off.
    def apply
      want = on?
      return if want == @applied
      @own ||= Hash[BATTLE.keys.map { |k| [k, Vocab.const_get(k).dup] }]
      BATTLE.each { |k, text| Vocab.const_get(k).replace(want ? text : @own[k]) }
      @applied = want
    end
  end
end
