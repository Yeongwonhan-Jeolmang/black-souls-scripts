#==============================================================================
# ** Turn Order                             BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Shows who acts next while you choose what to do in battle, so you know
#    whether there's time for one more attack or you should heal first.
#    You're green, enemies are red. The first one is acting now.
#
#  GOOD TO KNOW
#    - This game has no fixed turns: everyone has a gauge that fills with
#      their agility, and whoever's is full acts. This works out who that'll
#      be, the way the game does it.
#    - It goes by how things are now. Anything that changes someone's
#      agility or gauge, or kills them, changes what comes after it.
#    - Grey means they can't act when their turn comes, like when they're
#      asleep or stunned. They may recover before then.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module TurnOrder
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED = true   # false = don't show it
  MOST    = 8      # how many turns ahead, if there's room

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  # The next n to act, starting with the one choosing now.
  def self.forecast(n)
    step = ATB::REFRESH_FRAME
    list = ($game_party.alive_members + $game_troop.alive_members).map do |b|
      full = b.chanting? ? b.instance_variable_get(:@max_chant_count) : ATB::MAX_AP
      now  = b.chanting? ? b.instance_variable_get(:@chant_count) : b.ap
      [b, now, full, b.ap_gain_point * step]
    end
    first = BattleManager.actor || BattleManager.action_battler
    order = []
    if first && (e = list.find { |x| x[0] == first })
      order << first
      acted(e)
    end
    list = list.select { |e| e[3] > 0 }
    while order.size < n && !list.empty?
      # Someone whose turn has to wait is kept one point short of full by the
      # game, and filled up again before the next turn.
      list.each { |x| x[1] = x[2] if x[1] == x[2] - 1 }
      ticks = list.map { |e| e[1] >= e[2] ? 0 : ((e[2] - e[1]) / e[3].to_f - 0.000001).ceil }
      wait  = ticks.min
      e     = list[ticks.index(wait)]      # the first one, as in the game: allies before enemies
      list.each { |x| x[1] += x[3] * wait if x[1] < x[2] }
      order << e[0]
      acted(e)
    end
    order
  end

  def self.acted(e)
    e[1] = 0
    return unless e[0].chanting?
    e[2] = ATB::MAX_AP
  end

  # What it depends on.
  def self.state
    [BattleManager.actor] + ($game_party.alive_members + $game_troop.alive_members).map { |b| [b, b.ap, b.agi, b.states.map { |s| s.id }] }
  end
end

#==============================================================================
# ** The strip
#==============================================================================
class Window_TurnOrder < Window_Base
  ALLY = Color.new(150, 235, 150)
  FOE  = Color.new(255, 150, 130)
  GREY = Color.new(150, 150, 150)

  def initialize
    super(0, 0, Graphics.width, 24 + standard_padding * 2)
    self.z = 149
    self.back_opacity = 220
    self.visible = false
  end

  def standard_padding; 8; end

  def show_order(y)
    self.y = y
    self.visible = true
    now = TurnOrder.state
    return if now == @shown
    @shown = now
    draw(TurnOrder.forecast(TurnOrder.opt(:MOST)))
  end

  # As many as there's room for.
  def draw(order)
    contents.clear
    contents.font.size = 18
    arrow = text_size("→").width + 10
    x = 4
    order.each_with_index do |b, i|
      wide = text_size(b.name).width + 4
      break if i > 0 && x + arrow + wide > contents.width
      if i > 0
        change_color(system_color)
        draw_text(x, 0, arrow, 24, "→", 1)
        x += arrow
      end
      change_color(b.movable? ? b.actor? ? ALLY : FOE : GREY)
      draw_text(x, 0, [wide, contents.width - x].min, 24, b.name)
      contents.fill_rect(x, 22, wide - 4, 2, contents.font.color) if i == 0
      x += wide
    end
    change_color(normal_color)
  end
end

class Scene_Battle < Scene_Base
  alias turnorder_create_all_windows create_all_windows
  def create_all_windows
    turnorder_create_all_windows
    @turnorder_window = Window_TurnOrder.new
  end

  alias turnorder_update_basic update_basic
  def update_basic
    turnorder_update_basic
    turnorder_refresh
  end

  def turnorder_refresh
    w = @turnorder_window
    return if w.nil? || w.disposed?
    aiming   = @enemy_window.active
    choosing = [@party_command_window, @actor_command_window].any? { |c| c && c.active && c.open? }
    unless TurnOrder.opt(:ENABLED) && BattleManager.actor && (aiming || choosing)
      w.visible = false
      return
    end
    # Below what else is at the top.
    other = @enemyweakness_window
    y = 0
    y = @help_window.y + @help_window.height if @help_window && @help_window.visible
    y = other.y + other.height if other && !other.disposed? && other.visible
    w.show_order(y)
  end
end
