#==============================================================================
# ** Enemy Weaknesses                         BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Shows what an enemy is weak to, resists and is immune to, at the top
#    of the screen, while you pick a target. Move between the enemies and it
#    changes with them.
#
#    Before that, while you choose what to do, press I to look at the
#    enemies one by one. After the last one it closes again.
#
#    In the skill list, "Weak" stands next to your skills that hit a
#    weakness. "Weak 2" means of two of the enemies, not all of them.
#
#  GOOD TO KNOW
#    - "Fire x2" means fire does twice the damage, "Holy x0.5" half.
#    - After the statuses is how likely they are to work compared with
#      usual, if that's not 100%. Luck and the skill itself still count.
#    - It's what counts right now, so an enemy that changes form or puts up
#      a protection shows its new numbers.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module EnemyWeakness
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED   = true
  ON_TARGET = true   # show it while you pick a target
  IN_LIST   = true   # mark the skills that hit a weakness in the skill list
  STATUSES  = true   # also show poison, sleep and so on
  OPEN_KEY  = 0x49   # I

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  ELEMENTS = { 1 => "Physical", 2 => "Absorb", 3 => "Fire", 4 => "Ice", 5 => "Lightning", 6 => "Water",
               7 => "Earth", 8 => "Wind", 9 => "Holy", 10 => "Dark", 11 => "Axe", 12 => "Hellbreath" }
  STATES   = { 1 => "Instant death", 2 => "Poison", 3 => "Blind", 4 => "Silence", 5 => "Confusion", 6 => "Sleep",
               7 => "Paralysis", 8 => "Stun", 26 => "Bleed", 29 => "Burn", 31 => "Freeze", 56 => "Fear" }

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  # ["Fire", 2.0] for every element
  def self.elements(enemy)
    ELEMENTS.map { |id, name| [name, enemy.element_rate(id)] }
  end

  def self.states(enemy)
    STATES.map { |id, name| [name, enemy.state_resist?(id) ? 0.0 : enemy.state_rate(id)] }
  end

  # How many of the enemies now are weak to this skill.
  def self.weak_count(user, skill)
    return 0 unless user && skill && skill.for_opponent? && skill.damage.to_hp? && !skill.damage.recover?
    $game_troop.alive_members.count { |e| e.item_element_rate(user, skill) > 1.0 }
  end

  # What it depends on.
  def self.foes_now
    [opt(:ENABLED) && opt(:IN_LIST)] + $game_troop.alive_members.map { |e| [e.index, e.enemy_id, e.states.map { |s| s.id }] }
  end

  def self.times(rate)
    r = (rate * 100).round / 100.0
    "x" + (r == r.to_i ? r.to_i.to_s : r.to_s)
  end

  # Lines of [label, text, colour]
  def self.lines(enemy)
    el = elements(enemy)
    l  = [["Weak to",   el.select { |_, r| r > 1.0 }.map { |n, r| "#{n} #{times(r)}" }, :good],
          ["Resists",   el.select { |_, r| r > 0.0 && r < 1.0 }.map { |n, r| "#{n} #{times(r)}" }, :bad],
          ["Immune to", el.select { |_, r| r <= 0.0 }.map { |n, _| n }, :bad]]
    l = l.map { |label, names, colour| [label, names.empty? ? "Nothing" : names.join(", "), names.empty? ? :none : colour] }
    l << states_line(enemy) if opt(:STATUSES)
    l
  end

  # The shorter way to say it: what works, or what doesn't.
  def self.states_line(enemy)
    works, not_ = states(enemy).partition { |_, r| r > 0.0 }
    return ["Statuses", "Immune to all", :bad] if works.empty?
    part = works.map { |n, r| (r - 1.0).abs < 0.005 ? n : "#{n} #{(r * 100).round}%" }
    return ["Statuses", "All work" + odd(works), :good] if not_.empty?
    return ["Statuses", "Only #{part.join(', ')}", :none] if works.size <= not_.size
    ["Statuses", "All but #{not_.map { |n, _| n }.join(', ')}" + odd(works), :none]
  end

  # The chances that aren't 100%. The most common one is only said once.
  def self.odd(works)
    rates = works.map { |n, r| [n, (r * 100).round] }
    usual = rates.group_by { |_, r| r }.values.max_by { |g| g.size }[0][1]
    odd   = rates.reject { |_, r| r == usual }.group_by { |_, r| r }.sort_by { |r, _| -r }
    odd   = odd.map { |r, g| "#{r}%: #{g.map { |n, _| n }.join(', ')}" }
    odd << "#{odd.empty? ? 'each' : 'the rest'} #{usual}%" if usual != 100
    odd.empty? ? "" : " (#{odd.join('; ')})"
  end

  #--------------------------------------------------------------------------
  # * Hotkey (only while the game window is focused)
  #--------------------------------------------------------------------------
  GetAsyncKeyState    = Win32API.new('user32', 'GetAsyncKeyState', 'i', 'i')
  GetForegroundWindow = Win32API.new('user32', 'GetForegroundWindow', '', 'i')
  GAME_HWND = Win32API.new('user32', 'FindWindowA', 'pp', 'i').call('RGSS Player', 0)

  def self.poll_key
    down = (GetAsyncKeyState.call(OPEN_KEY) & 0x8000) != 0
    down &&= [0x10, 0x11, 0x12].all? { |k| (GetAsyncKeyState.call(k) & 0x8000) == 0 }   # not with Shift, Ctrl or Alt
    down &&= (GAME_HWND == 0 || GetForegroundWindow.call == GAME_HWND)
    @requested = true if down && !@was_down && SceneManager.scene.is_a?(Scene_Battle)
    @was_down = down
  end

  def self.requested?;    @requested;         end
  def self.clear_request; @requested = false; end
end

class Window_EnemyWeakness < Window_Base
  LINE = 20
  GOOD = Color.new(130, 230, 130)
  BAD  = Color.new(255, 150, 130)

  attr_reader :enemy

  def initialize
    super(0, 0, Graphics.width, LINE * 5 + standard_padding * 2)
    self.z = 150             # over the skill list, which stays open while you aim
    self.back_opacity = 230
    self.visible = false
  end

  # Redraws only when something changed.
  def show_enemy(enemy, hint)
    now = [enemy.object_id, enemy.name, hint, EnemyWeakness.lines(enemy)]
    unless now == @shown
      @shown = now
      draw(enemy, hint, now[3])
    end
    @enemy = enemy
    self.visible = true
  end

  def put_away
    @enemy = nil
    self.visible = false
  end

  def draw(enemy, hint, lines)
    contents.clear
    contents.font.size = 18
    change_color(system_color)
    draw_text(0, 0, 450, LINE, enemy.name)
    change_color(normal_color, false)
    draw_text(450, 0, contents.width - 450, LINE, hint, 2)
    lines.each_with_index do |(label, text, colour), i|
      y = (i + 1) * LINE
      contents.font.size = 18
      change_color(system_color)
      draw_text(0, y, 98, LINE, label)
      change_color(colour == :good ? GOOD : colour == :bad ? BAD : normal_color)
      room = contents.width - 104
      contents.font.size -= 1 while contents.font.size > 12 && text_size(text).width > room
      draw_text(104, y, room, LINE, text)
    end
    change_color(normal_color)
  end
end

#==============================================================================
# ** The skill list: "Weak" next to what hits a weakness
#==============================================================================
class Window_BattleSkill < Window_SkillList
  WEAK = Color.new(130, 230, 130)

  # The list is only drawn when it opens, so the marks have to be up to date.
  alias enemyweakness_show show
  def show
    if @actor && @enemyweakness_foes != EnemyWeakness.foes_now
      refresh
    end
    enemyweakness_show
  end

  def refresh
    super
    @enemyweakness_foes = EnemyWeakness.foes_now
  end

  def draw_item(index)
    super
    skill = @data[index]
    return unless skill && $game_party.in_battle && EnemyWeakness.opt(:ENABLED) && EnemyWeakness.opt(:IN_LIST)
    n = EnemyWeakness.weak_count(@actor, skill)
    return if n == 0
    rect = item_rect(index)
    size = contents.font.size
    contents.font.size = 16
    change_color(WEAK, enable?(skill))
    text = n == $game_troop.alive_members.size ? "Weak" : "Weak #{n}"
    draw_text(rect.x + rect.width - 100, rect.y, 58, line_height, text, 2)   # left of the cost
    contents.font.size = size
    change_color(normal_color)
  end
end

class Scene_Battle < Scene_Base
  alias enemyweakness_create_all_windows create_all_windows
  def create_all_windows
    enemyweakness_create_all_windows
    @enemyweakness_window = Window_EnemyWeakness.new
  end

  alias enemyweakness_update_basic update_basic
  def update_basic
    enemyweakness_update_basic
    enemyweakness_refresh
  end

  def enemyweakness_refresh
    return unless @enemyweakness_window && !@enemyweakness_window.disposed?
    pressed = EnemyWeakness.requested?
    EnemyWeakness.clear_request
    foes = $game_troop.alive_members
    if !EnemyWeakness.opt(:ENABLED) || foes.empty?
      @enemyweakness_at = nil
    elsif @enemy_window.active
      foe = @enemy_window.enemy
      return @enemyweakness_window.show_enemy(foe, "") if foe && EnemyWeakness.opt(:ON_TARGET)
    elsif enemyweakness_choosing?
      if pressed
        Sound.play_cursor
        @enemyweakness_at = @enemyweakness_at ? @enemyweakness_at + 1 : 0
        @enemyweakness_at = nil if @enemyweakness_at >= foes.size
      end
      if @enemyweakness_at
        at = [@enemyweakness_at, foes.size - 1].min
        return @enemyweakness_window.show_enemy(foes[at], "#{at + 1}/#{foes.size}   I: #{at + 1 < foes.size ? 'next' : 'close'}")
      end
    else
      @enemyweakness_at = nil
    end
    @enemyweakness_window.put_away
  end

  def enemyweakness_choosing?
    [@party_command_window, @actor_command_window, @skill_window, @item_window].any? { |w| w && w.active && w.open? }
  end
end

#==============================================================================
# ** Hotkey
#==============================================================================
class << Input
  alias enemyweakness_update update
  def update
    enemyweakness_update
    EnemyWeakness.poll_key rescue nil
  end
end
