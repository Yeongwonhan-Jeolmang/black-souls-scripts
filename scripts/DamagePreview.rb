#==============================================================================
# ** Damage Preview                         BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    While you pick a target, shows how much your attack, skill or item will
#    do to that enemy, and whether it would kill it. Attacks that hit
#    everyone have no target to pick, so for those it's shown while they're
#    selected in the list.
#
#    The same for healing: how much HP or MP it gives, and how much of that
#    would be wasted.
#
#  GOOD TO KNOW
#    - It uses the game's own numbers: the skill's formula, weaknesses,
#      defense, buffs and guarding. "240-360" is the lowest and highest it
#      can do. Critical hits do three times that.
#    - It goes by how things are now. Your enemies may act, guard or change
#      before you hit, and a boss with another form isn't done yet.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module DamagePreview
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED = true   # false = no preview
  AREA    = true   # also for attacks on all enemies, in the skill list
  CHANCES = true   # the chance to hit and to do a critical hit
  HEALING = true   # also for healing

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  LAST_STAND = 59  # the state that leaves you 1 HP instead of dying

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  Numbers = Struct.new(:low, :high, :crit, :hits, :hit, :cri, :reflect, :last_stand)

  # Does this do damage to an enemy's HP?
  def self.attack?(item)
    item && item.for_opponent? && [1, 5].include?(item.damage.type)
  end

  # The same steps as Game_Battler#make_damage_value, without the dice.
  def self.numbers(user, item, target)
    base = item.damage.eval(user, target, $game_variables)
    base *= target.item_element_rate(user, item)
    base *= target.pdr if item.physical?
    base *= target.mdr if item.magical?
    base *= target.rec if item.damage.recover?
    low, high  = ends(target, item, base)
    _, crit    = ends(target, item, target.apply_critical(base))
    cri = target.item_cri(user, item)
    cri = 0.0 if high <= 0
    all = defined?(OneHitKill) && OneHitKill.applies?(user, target, item)
    low, high, cri = [target.hp, 1].max, [target.hp, 1].max, 0.0 if all
    hit = [[target.item_hit(user, item), 0.0].max, 1.0].min * (1.0 - [[target.item_eva(user, item), 0.0].max, 1.0].min)
    Numbers.new(low, high, crit, hits(user, item), hit, [cri, 1.0].min, [target.item_mrf(user, item), 1.0].min,
                target.state?(LAST_STAND) && target.hp > 1)
  end

  def self.ends(target, item, value)
    amp = [value.abs * item.damage.variance / 100, 0].max.to_i
    [value - amp, value + amp].map { |v| target.apply_guard(v).to_i }
  end

  # How often it hits one enemy.
  def self.hits(user, item)
    n = item.need_selection? && item == $data_skills[user.attack_skill_id] ? 1 + user.atk_times_add.to_i : 1
    n * item.repeats
  end

  def self.comma(n); n.to_i.to_s.reverse.scan(/\d{1,3}/).join(",").reverse; end

  def self.range(low, high)
    low == high ? comma(high) : "#{comma(low)}-#{comma(high)}"
  end

  def self.amount(n)
    return "No damage" if n.high == 0
    return "Heals it by #{range(-n.high, -n.low)}" if n.high < 0
    low = [n.low, 0].max
    text = "#{range(low, n.high)} damage"
    n.hits > 1 ? "#{n.hits} hits of #{range(low, n.high)}: #{range(low * n.hits, n.high * n.hits)} damage" : text
  end

  # [text, :good/:maybe/:none]
  def self.verdict(n, hp)
    return ["", :none] if n.high <= 0
    low, high = [n.low, 0].max * n.hits, n.high * n.hits
    if n.last_stand && high >= hp
      return ["Leaves it 1 HP: it's holding on", :maybe]
    elsif low >= hp
      return ["Kills it#{sure?(n) ? '' : n.hits > 1 ? ' if every hit lands' : ' if it hits'}", :good]
    elsif high >= hp
      return ["Might kill it", :maybe]
    elsif n.cri > 0 && n.crit * n.hits >= hp
      return ["Only a critical hit can kill it", :maybe]
    end
    turns = (hp / ((low + high) / 2.0)).ceil
    ["Won't kill it: it takes about #{turns > 99 ? 'a hundred or more' : turns}", :none]
  end

  def self.sure?(n); n.hit >= 0.995 && n.reflect < 0.005; end

  def self.chances(n)
    return "" if !opt(:CHANCES) || n.high <= 0
    list = []
    list << "Hits #{(n.hit * 100).round}%"
    list << "Critical #{(n.cri * 100).round}%" if n.cri >= 0.005
    list << "Reflected #{(n.reflect * 100).round}%" if n.reflect >= 0.005
    list.join("   ")
  end

  # Lines for one target: [damage, chances, what comes of it, its colour]
  def self.one(user, item, target)
    n = numbers(user, item, target)
    text, kind = verdict(n, target.hp)
    [amount(n), chances(n), text, kind]
  end

  #--------------------------------------------------------------------------
  # * Healing: [lowest HP, highest HP, MP], brings back?
  #--------------------------------------------------------------------------
  HP, MP, REMOVE = 11, 12, 22      # item effects
  DEATH = 1

  def self.heals?(item)
    item && item.for_friend? && (item.damage.recover? || item.effects.any? { |e| [HP, MP].include?(e.code) })
  end

  # The same steps as Game_Battler#item_apply.
  def self.healing(user, item, target)
    low = high = mp = 0
    if item.damage.recover?
      n = numbers(user, item, target)
      a = [n.low, n.high].map { |v| -v }.sort
      if item.damage.to_mp? then mp += a[0]
      elsif blocked(target, 0) < 100 then low, high = a
      end
    end
    pha = item.is_a?(RPG::Item) ? user.pha : 1
    item.effects.each do |e|
      case e.code
      when HP
        v = blocked(target, 0) >= 100 ? 0 : ((target.mhp * e.value1 + e.value2) * target.rec * pha).to_i
        low  += v
        high += v
      when MP
        mp += blocked(target, 1) >= 100 ? 0 : ((target.mmp * e.value1 + e.value2) * target.rec * pha).to_i
      when REMOVE then (low += 1; high += 1) if e.data_id == DEATH && target.dead? && high == 0
      end
    end
    [low * item.repeats, high * item.repeats, mp * item.repeats]
  end

  # The chance in percent that a status stops it (0 = HP, 1 = MP).
  def self.blocked(target, kind)
    return 0 unless RPG::BaseItem.method_defined?(:hm_rv_array)
    target.feature_objects.inject(0) { |sum, f| sum + f.hm_rv_array[kind] }
  end

  def self.heal_one(user, item, target)
    if item.for_dead_friend? != target.dead?
      return ["No effect", "", target.dead? ? "#{target.name} is down" : "#{target.name} isn't down", :none]
    end
    low, high, mp = healing(user, item, target)
    stop = high == 0 && blocked(target, 0) >= 100 && (item.damage.recover? || item.effects.any? { |e| e.code == HP })
    return ["No effect", "", "A status stops #{target.name} from getting HP back", :none] if stop && mp == 0
    gets = []
    gets << "#{range(low, high)} HP" if high > 0
    gets << "#{comma(mp)} MP"        if mp > 0
    text = "#{target.dead? ? 'Brings back with' : 'Heals'} #{gets.empty? ? 'nothing' : gets.join(' and ')}"
    [text, ""] + waste(target, low, high, mp)
  end

  # What's more than there's room for.
  def self.waste(target, low, high, mp)
    need, thirst = target.mhp - target.hp, target.mmp - target.mp
    lost = []
    a, b = [low - need, 0].max, [high - need, 0].max
    lost << (a == b ? "#{comma(b)} HP" : a == 0 ? "up to #{comma(b)} HP" : "#{range(a, b)} HP") if b > 0
    lost << "#{comma(mp - thirst)} MP" if mp > thirst
    return ["#{lost.join(' and ')} wasted", (high <= 0 || low - a <= 0) && (mp <= 0 || thirst <= 0) ? :none : :maybe] unless lost.empty?
    left = need - high
    return ["Nothing wasted", :good] if high <= 0 || left <= 0
    ["Nothing wasted, still #{need - low == left ? '' : 'about '}#{comma(need - (low + high) / 2)} HP short", :good]
  end

  # For healing without a target to pick: yourself or everyone.
  def self.heal_all(user, item)
    list = item.for_user? ? [user] : $game_party.members.select { |m| m.dead? == item.for_dead_friend? }
    return ["No effect", "", "Nobody is down", :none] if list.empty?
    return heal_one(user, item, list[0]) if item.for_user?
    all  = list.map { |m| healing(user, item, m) }
    low, high, mp = all.map { |a| a[0] }.min, all.map { |a| a[1] }.max, all.map { |a| a[2] }.max
    gets = []
    gets << "#{range(low, high)} HP" if high > 0
    gets << "#{comma(mp)} MP"        if mp > 0
    full = list.zip(all).select { |m, a| m.mhp - m.hp < a[0] || a[0] == 0 }.map { |m, _| m.name }
    text = full.empty? ? "Nothing wasted" : full.size == list.size ? "Some of it wasted on everyone" : "Some of it wasted on #{full.join(', ')}"
    ["#{item.for_dead_friend? ? 'Brings everyone back with' : 'Heals everyone by'} #{gets.join(' and ')}", "", text, full.empty? ? :good : :maybe]
  end

  # For an attack without a target to pick.
  def self.everyone(user, item, foes)
    all  = foes.map { |f| [f, numbers(user, item, f)] }
    low  = all.map { |_, n| [n.low, 0].max }.min
    high = all.map { |_, n| n.high }.max
    return ["No damage", "", "", :none] if high <= 0
    each = all[0][1].hits
    if item.for_random?
      head = "#{item.number_of_targets * item.repeats} hits on random enemies: #{range(low, high)} each"
      return [head, "", "", :none]
    end
    head  = "All enemies: #{each > 1 ? "#{each} hits of " : ''}#{range(low, high)} damage"
    kinds = all.map { |f, n| [f, verdict(n, f.hp)[1]] }
    dead  = kinds.select { |_, k| k == :good }.map { |f, _| f.name }
    maybe = kinds.select { |_, k| k == :maybe }.map { |f, _| f.name }
    text  = [["Kills", dead], ["Might kill", maybe]].reject { |_, l| l.empty? }.map { |t, l|
      "#{t} #{l.size == foes.size && foes.size > 1 ? 'all of them' : l.size > 2 ? "#{l.size} of #{foes.size}" : l.join(' and ')}"
    }.join(". ")
    hit = all.map { |_, n| n.hit }.min
    [head, opt(:CHANCES) ? "Hits #{(hit * 100).round}%" : "", text.empty? ? "Kills none of them" : text, dead.any? ? :good : maybe.any? ? :maybe : :none]
  end
end

#==============================================================================
# ** The box
#==============================================================================
class Window_DamagePreview < Window_Base
  LINE   = 20
  COLORS = { :good => Color.new(130, 230, 130), :maybe => Color.new(255, 215, 120), :none => Color.new(225, 225, 225) }

  def initialize
    super(128, 0, Graphics.width - 128, LINE * 2 + standard_padding * 2)
    self.z = 151
    self.back_opacity = 230
    self.visible = false
  end

  def standard_padding; 8; end

  def show_lines(lines, y)
    self.y = y
    self.visible = true
    return if lines == @shown
    @shown = lines
    contents.clear
    contents.font.size = 18
    side = lines[1].empty? ? 0 : text_size(lines[1]).width + 8
    change_color(normal_color)
    draw_text(4, 0, contents.width - 8 - side, LINE, lines[0])
    change_color(system_color)
    draw_text(contents.width - 4 - side, 0, side, LINE, lines[1], 2)
    change_color(COLORS[lines[3]])
    draw_text(4, LINE, contents.width - 8, LINE, lines[2])
  end
end

class Scene_Battle < Scene_Base
  alias damagepreview_create_all_windows create_all_windows
  def create_all_windows
    damagepreview_create_all_windows
    @damagepreview_window = Window_DamagePreview.new
  end

  alias damagepreview_update_basic update_basic
  def update_basic
    damagepreview_update_basic
    damagepreview_refresh
  end

  def damagepreview_refresh
    w = @damagepreview_window
    return if w.nil? || w.disposed?
    lines, y = DamagePreview.opt(:ENABLED) ? damagepreview_lines : nil
    lines ? w.show_lines(lines, y) : w.visible = false
  end

  # [lines, y], or nil. Only worked out again when something changed.
  def damagepreview_lines
    user = BattleManager.actor
    return nil unless user
    if @enemy_window.active
      item = user.input && user.input.item
      foe  = @enemy_window.enemy
      return nil unless foe && DamagePreview.attack?(item)
      return [damagepreview_cache(user, item, [foe]) { DamagePreview.one(user, item, foe) }, damagepreview_top]
    end
    if @actor_window.active
      item = user.input && user.input.item
      pal  = $game_party.members[@actor_window.index]
      return nil unless pal && DamagePreview.opt(:HEALING) && DamagePreview.heals?(item)
      return [damagepreview_cache(user, item, [pal]) { DamagePreview.heal_one(user, item, pal) }, @actor_window.y - @damagepreview_window.height]
    end
    list = [@skill_window, @item_window].find { |l| l && l.active && l.visible }
    item = list && list.item
    return nil if item.nil? || item.need_selection?
    heal = DamagePreview.heals?(item) && DamagePreview.opt(:HEALING)
    return nil unless heal || (DamagePreview.attack?(item) && DamagePreview.opt(:AREA))
    foes = heal ? $game_party.members : $game_troop.alive_members
    return nil if foes.empty?
    # At the end of the list the cursor isn't in.
    low  = list.cursor_rect.y > (list.height - list.standard_padding * 2) / 2
    [damagepreview_cache(user, item, foes) { heal ? DamagePreview.heal_all(user, item) : DamagePreview.everyone(user, item, foes) },
     low ? list.y : list.y + list.height - @damagepreview_window.height]
  end

  # Below what else is at the top. At the bottom it would cover the enemies'
  # HP bars.
  def damagepreview_top
    [@help_window, @enemyweakness_window, @turnorder_window].map { |w| w && !w.disposed? && w.visible ? w.y + w.height : 0 }.max
  end

  def damagepreview_cache(user, item, foes)
    now = [user, item, DamagePreview.opt(:CHANCES)] + ([user] + foes).map { |b| [b.object_id, b.hp, b.mp, b.tp, b.states.map { |s| s.id }, b.instance_variable_get(:@buffs).to_a.dup] }
    now << (defined?(OneHitKill) && OneHitKill.enabled?)
    return @damagepreview_last if now == @damagepreview_now
    @damagepreview_now  = now
    @damagepreview_last = yield
  end
end
