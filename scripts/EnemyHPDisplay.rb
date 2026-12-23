#==============================================================================
# ** Enemy HP Display                         BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Shows enemy HP numbers in battle, bosses included. The small HP bar
#    each enemy has is made a little taller and the number is drawn INSIDE
#    it. The text shrinks to fit, and falls back to a shorter format if
#    needed, so numbers never spill out and overlap in big groups.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module EnemyHPDisplay
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED    = true          # false = this script does nothing

  # :current_max (1234/5000), :current (1234) or :percent (25%)
  FORMAT     = :current_max

  BAR_HEIGHT = 12            # the game's own is 4, too thin for text
  FONT_MAX   = 14            # largest font size tried
  FONT_MIN   = 11            # smallest font size tried
  COLOR      = Color.new(255, 255, 255)

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  def self.text(hp, mhp, format)
    case format
    when :current then hp.to_s
    when :percent then percent(hp, mhp)
    else "#{hp}/#{mhp}"
    end
  end

  # Never 0% while it's still alive.
  def self.percent(hp, mhp)
    return "0%" if mhp <= 0 || hp <= 0
    "#{[hp * 100 / mhp, 1].max}%"
  end

  # Formats to try, starting with the chosen one.
  def self.fallbacks
    order = [:current_max, :current, :percent]
    order[(order.index(opt(:FORMAT)) || 0)..-1]
  end
end

#==============================================================================
# ** The bar under each enemy (script "敵のHP表示")
#==============================================================================
class Sprite_EnemyStatus < Sprite_Base
  #--------------------------------------------------------------------------
  # * Taller bar with the number inside it, in the place the game puts it
  #--------------------------------------------------------------------------
  alias enemyhpdisplay_draw_hp_mp_bar draw_hp_mp_bar
  def draw_hp_mp_bar(enemy_sprite, old_x, next_x, can_shift)
    unless EnemyHPDisplay.opt(:ENABLED) && Saba::SesUi::SHOW_HP_BAR
      return enemyhpdisplay_draw_hp_mp_bar(enemy_sprite, old_x, next_x, can_shift)
    end
    enemy  = enemy_sprite.battler
    width  = Saba::SesUi::BAR_WIDTH
    height = EnemyHPDisplay::BAR_HEIGHT
    x = enemy_sprite.x
    y = container_y(enemy_sprite)
    shift = false
    if can_shift
      margin = Saba::SesUi::USE_BACKGROUND_IMAGE ?
               Saba::SesUi::MARGIN_LEFT + Saba::SesUi::MARGIN_RIGHT : 4
      if x + width + margin > next_x || old_x + width + margin > x
        y -= height + 6   # clear of the bars next to it
        shift = true
      end
    end
    x -= width / 2
    y += Saba::SesUi::BAR_OFFSET_Y
    enemyhpdisplay_background(x, y, width, height)
    fill = enemy.mhp > 0 ? width * enemy.hp / enemy.mhp : 0
    fill = [fill, Saba::SesUi::BAR_MIN_WIDTH].max
    self.bitmap.gradient_fill_rect(x, y, fill, height, hp_gauge_color1, hp_gauge_color2)
    enemyhpdisplay_text_in_bar(enemy, x, y, width, height)
    shift
  end

  #--------------------------------------------------------------------------
  # * Frame and background sized to the taller bar
  #--------------------------------------------------------------------------
  def enemyhpdisplay_background(x, y, width, height)
    self.bitmap.fill_rect(x - 2, y - 2, width + 4, height + 4, Color.new(0, 0, 0, 200))
    self.bitmap.fill_rect(x - 1, y - 1, width + 2, height + 2, Color.new(150, 140, 120, 200))
    self.bitmap.fill_rect(x, y, width, height, Color.new(30, 26, 26))
  end

  #--------------------------------------------------------------------------
  # * Number that always fits inside the bar
  #--------------------------------------------------------------------------
  def enemyhpdisplay_text_in_bar(enemy, x, y, width, height)
    font = self.bitmap.font
    old = [font.size, font.color.dup, font.bold, font.outline]
    font.bold = false
    font.outline = true
    font.color = EnemyHPDisplay::COLOR
    room = width - 4
    text = nil
    EnemyHPDisplay.fallbacks.each do |format|
      try = EnemyHPDisplay.text(enemy.hp, enemy.mhp, format)
      size = EnemyHPDisplay::FONT_MAX
      font.size = size
      while self.bitmap.text_size(try).width > room && size > EnemyHPDisplay::FONT_MIN
        size -= 1
        font.size = size
      end
      if self.bitmap.text_size(try).width <= room
        text = try
        break
      end
    end
    if text
      th = font.size + 4   # vertically centred on the bar
      self.bitmap.draw_text(x + 2, y + (height - th) / 2, room, th, text, 1)
    end
    font.size, font.color, font.bold, font.outline = old
  end
end
