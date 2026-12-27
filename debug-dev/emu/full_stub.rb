# Richer RGSS3 stand-in so the game's whole script list can be loaded in order.
$FULL_STUB = true
require_relative 'rgss_stub'

class Win32API
  def initialize(*a); end
  def call(*a); 0; end
end
def msgbox(*a); end
def msgbox_p(*a); end
def rgss_main; end
def rgss_stop; end
def load_data(f)
  f = data_path(f)
  return shared_map(f) if SHARE_MAPS && !$OWN_MAPS && f =~ /Map\d+\.rvdata2\z/
  return LazyData.new(f) if LAZY_DATA.include?(File.basename(f.to_s)) && File.exist?(f)
  Marshal.load(File.binread(f))
rescue
  nil
end
# Tests set up the same maps hundreds of times, so each map file is read once
# per process. The one copy is frozen all the way down: anything that would
# change it (and so leak into the next check) raises a FrozenError instead.
# A test that needs that sets $OWN_MAPS = true and gets a new copy every time.
SHARE_MAPS = RUBY_VERSION >= '3.1'   # when Marshal learned to freeze
MAPS_READ  = {}
def shared_map(f)
  MAPS_READ[File.basename(f)] ||= Marshal.load(File.binread(f), freeze: true)
end
# "Data/..." read from the shared copy when the test runs in a worker's own
# folder (run_all runs several tests at once, each in its own folder).
def data_path(f)
  return f if File.exist?(f) || !defined?(Cfg) || f.to_s !~ /\AData[\/\\]/
  File.join(File.dirname(Cfg::DATA_COPY), f)
end
# Big data files the tests rarely touch are read the first time something
# uses them (each test started a little slower for reading them up front).
LAZY_DATA = %w[Animations.rvdata2]
class LazyData < BasicObject
  def initialize(f); @f = ::File.expand_path(f); end   # the test may move to another folder
  def __real; @real ||= ::Marshal.load(::File.binread(@f)); end
  def method_missing(*a, &b); __real.__send__(*a, &b); end
  def respond_to_missing?(*a); __real.respond_to?(*a); end
  def ==(o); __real == o; end
  def !=(o); __real != o; end
  def !; !__real; end
end
def save_data(o, f); File.binwrite(f, Marshal.dump(o)); end

# RGSS Table: up to 3 dimensions of 16-bit signed numbers (map tiles,
# regions, tileset flags...). Loads the real data from the game files.
class Table
  attr_reader :xsize, :ysize, :zsize
  def initialize(x = 1, y = 1, z = 1); resize(x, y, z); end
  def resize(x, y = 1, z = 1)
    @xsize, @ysize, @zsize = x, y, z
    @d = [Array.new(x * y * z, 0)]
  end
  def index(x, y = 0, z = 0)
    return nil if x < 0 || y < 0 || z < 0 || x >= @xsize || y >= @ysize || z >= @zsize
    x + y * @xsize + z * @xsize * @ysize
  end
  # By far the most called method in the tests, so index and data are written out here.
  def [](x, y = 0, z = 0)
    return nil if x < 0 || y < 0 || z < 0 || x >= @xsize || y >= @ysize || z >= @zsize
    d = @d[0]
    d = data if d.is_a?(String)
    d[x + (y + z * @ysize) * @xsize]
  end
  def []=(*a); raise FrozenError, "can't modify a map that's shared between checks" if frozen?; v = a.pop; n = index(*a); data[n] = v if n; end
  # Tables loaded from the game's files keep their bytes and unpack them the
  # first time they're read: most (animation frames, tileset flags) never are,
  # and unpacking them all made every test start half a second slower.
  # (@d is a list of one, so this also works for a frozen table.)
  def data; d = @d[0]; d.is_a?(String) ? @d[0] = d.unpack('s*') : d; end
  def self._load(s)
    _dim, x, y, z, _n = s[0, 20].unpack('l5')
    t = allocate
    t.instance_variable_set(:@xsize, x); t.instance_variable_set(:@ysize, y); t.instance_variable_set(:@zsize, z)
    t.instance_variable_set(:@d, [s[20..-1]])
    t
  end
  def _dump(l); [3, @xsize, @ysize, @zsize, data.size].pack('l5') + data.pack('s*'); end
end
class Tone
  attr_accessor :red, :green, :blue, :gray
  def initialize(*a); set(*a); end
  def set(r = 0, g = 0, b = 0, gr = 0)
    r, g, b, gr = r.red, r.green, r.blue, r.gray if r.is_a?(Tone)
    @red, @green, @blue, @gray = r, g, b, gr
  end
end
class Color
  def ==(o); o.is_a?(Color) && to_a == o.to_a; end
  # Without numbers it's see-through black, and the parts stay between 0 and 255.
  def initialize(*a)
    a = [0, 0, 0, 0] if a.empty?
    self.red, self.green, self.blue, self.alpha = a[0], a[1], a[2], a[3] || 255
  end
  %w[red green blue alpha].each { |n| define_method(n + '=') { |v| instance_variable_set('@' + n, [[v, 0].max, 255].min) } }
end
class Rect; def set(*a); a = a[0].to_a if a[0].is_a?(Rect); initialize(*a); end; def empty; set(0,0,0,0); end; def ==(o); o.is_a?(Rect) && to_a == o.to_a; end; end
class Font; def self.exist?(n); true; end; def dup; Marshal.load(Marshal.dump(self)) rescue super; end; end
class Bitmap
  def blur; end; def radial_blur(*a); end; def hue_change(*a); end
  def get_pixel(*a); Color.new; end; def set_pixel(*a); end
  def clear_rect(*a); end; def font=(f); @font = f; end
end
class Viewport; def initialize(*a); @z = 0; @ox = @oy = 0; @visible = true; @rect = a[0].is_a?(Rect) ? a[0].dup : Rect.new(*(a.size == 4 ? a : [0,0,640,480])); @color = Color.new; @tone = Tone.new; end; def update; end
  attr_accessor :color, :tone; def update; end; def flash(*a); end; def dispose; @disposed = true; end; def disposed?; !!@disposed; end; end
class Sprite
  attr_accessor :bush_depth, :bush_opacity, :wave_amp, :wave_length, :wave_speed, :wave_phase, :angle, :mirror
  def flash(*a); end
end
class Plane < Sprite; end
class Tilemap
  attr_accessor :bitmaps, :map_data, :flash_data, :flags, :ox, :oy, :visible, :viewport
  def initialize(*a); @bitmaps = []; end
  def update; end; def dispose; end; def disposed?; false; end
end
$WINDOWS = []
class Window
  attr_accessor :x, :y, :z, :width, :height, :contents, :windowskin, :opacity, :back_opacity,
                :contents_opacity, :openness, :visible, :active, :ox, :oy, :padding, :padding_bottom,
                :viewport, :cursor_rect, :arrows_visible, :pause, :tone
  def initialize(x = 0, y = 0, w = 0, h = 0)
    @x, @y, @width, @height = x, y, w, h
    @z = 100; @opacity = 255; @back_opacity = 192; @contents_opacity = 255; @openness = 255
    @visible = true; @active = true; @ox = @oy = 0; @padding = 12; @padding_bottom = 12
    @cursor_rect = Rect.new; @contents = Bitmap.new(1, 1); @tone = Tone.new
    $WINDOWS << self
  end
  def move(x, y, w, h); @x, @y, @width, @height = x, y, w, h; end
  def open?; @openness == 255; end
  def close?; @openness == 0; end
  def update; end
  def dispose; @disposed = true; end
  def disposed?; @disposed; end
end
module Audio
  def self.method_missing(*a); end
end
module Input
  @trig = {}
  def self.update; end
  def self.trigger?(k); !!@trig.delete(k); end
  def self.press?(k); false; end
  def self.repeat?(k); false; end
  def self.dir4; 0; end
  def self.dir8; 0; end
  def self.push(k); @trig[k] = true; end
end
module Graphics
  @frame_count = 0; @frame_rate = 60; @brightness = 255
  class << self; attr_accessor :frame_count, :brightness, :frame_rate; end
  def self.update; @frame_count += 1; end
  def self.resize_screen(*a); end
  def self.freeze; end; def self.transition(*a); end; def self.wait(*a); end
  def self.fadeout(*a); end; def self.fadein(*a); end; def self.frame_reset; end
  def self.snap_to_bitmap; Bitmap.new(640, 480); end; def self.play_movie(*a); end
end
module RPG
  class BaseItem
    attr_accessor :id, :name, :icon_index, :description, :features, :note
    def initialize; @id = 0; @name = ''; @icon_index = 0; @description = ''; @features = []; @note = ''; end
    class Feature; attr_accessor :code, :data_id, :value; def initialize(c = 0, d = 0, v = 0); @code, @data_id, @value = c, d, v; end; end
  end
  class UsableItem < BaseItem
    attr_accessor :scope, :occasion, :speed, :success_rate, :repeats, :tp_gain, :hit_type, :animation_id, :damage, :effects
    class Damage; attr_accessor :type, :element_id, :formula, :variance, :critical; end
    class Effect; attr_accessor :code, :data_id, :value1, :value2; def initialize(c = 0, d = 0, v1 = 0, v2 = 0); @code, @data_id, @value1, @value2 = c, d, v1, v2; end; end   # as RGSS's
    # As in the RGSS3 reference.
    def for_opponent?; [1, 2, 3, 4, 5, 6].include?(@scope); end
    def for_friend?;   [7, 8, 9, 10, 11].include?(@scope);  end
    def for_dead_friend?; [9, 10].include?(@scope);         end
    def for_user?;     @scope == 11;                        end
    def for_one?;      [1, 3, 7, 9, 11].include?(@scope);   end
    def for_random?;   [3, 4, 5, 6].include?(@scope);       end
    def number_of_targets; for_random? ? @scope - 2 : 0;    end
    def for_all?;      [2, 8, 10].include?(@scope);         end
    def need_selection?; [1, 7, 9].include?(@scope);        end
    def battle_ok?;    [0, 1].include?(@occasion);          end
    def menu_ok?;      [0, 2].include?(@occasion);          end
    def certain?;      @hit_type == 0;                      end
    def physical?;     @hit_type == 1;                      end
    def magical?;      @hit_type == 2;                      end
  end
  class Skill < UsableItem; attr_accessor :stype_id, :mp_cost, :tp_cost, :message1, :message2, :required_wtype_id1, :required_wtype_id2; end
  class Item < UsableItem; attr_accessor :itype_id, :price, :consumable; def key_item?; @itype_id == 2; end; end
  class EquipItem < BaseItem; attr_accessor :price, :etype_id, :params; end
  class Weapon < EquipItem; attr_accessor :wtype_id, :animation_id; end
  class Armor < EquipItem; attr_accessor :atype_id; end
  class Actor < BaseItem; attr_accessor :nickname, :class_id, :initial_level, :max_level, :character_name, :character_index, :face_name, :face_index, :equips; end
  class Class < BaseItem; attr_accessor :exp_params, :params, :learnings; class Learning; attr_accessor :level, :skill_id, :note; end; end
  class Enemy < BaseItem; attr_accessor :battler_name, :battler_hue, :params, :exp, :gold, :drop_items, :actions
    class DropItem; attr_accessor :kind, :data_id, :denominator; end
    class Action; attr_accessor :skill_id, :condition_type, :condition_param1, :condition_param2, :rating; end; end
  class State < BaseItem; attr_accessor :restriction, :priority, :remove_at_battle_end, :remove_by_restriction, :auto_removal_timing, :min_turns, :max_turns, :remove_by_damage, :chance_by_damage, :remove_by_walking, :steps_to_remove, :message1, :message2, :message3, :message4; end
  class Troop; attr_accessor :id, :name, :members, :pages
    class Member; attr_accessor :enemy_id, :x, :y, :hidden; end
    class Page; attr_accessor :condition, :span, :list; class Condition; attr_accessor :turn_ending, :turn_valid, :enemy_valid, :actor_valid, :switch_valid, :turn_a, :turn_b, :enemy_index, :enemy_hp, :actor_id, :actor_hp, :switch_id; end; end; end
  class Animation; attr_accessor :id, :name, :animation1_name, :animation1_hue, :animation2_name, :animation2_hue, :position, :frame_max, :frames, :timings
    class Frame; attr_accessor :cell_max, :cell_data; end
    class Timing; attr_accessor :frame, :se, :flash_scope, :flash_color, :flash_duration; end; end
  class Tileset; attr_accessor :id, :mode, :name, :tileset_names, :flags, :note; end
  class CommonEvent; attr_accessor :id, :name, :trigger, :switch_id, :list; def autorun?; @trigger == 1; end; def parallel?; @trigger == 2; end; end
  class Map; attr_accessor :display_name, :tileset_id, :width, :height, :scroll_type, :specify_battleback, :battleback1_name, :battleback2_name, :autoplay_bgm, :bgm, :autoplay_bgs, :bgs, :disable_dashing, :encounter_list, :encounter_step, :parallax_name, :parallax_loop_x, :parallax_loop_y, :parallax_sx, :parallax_sy, :parallax_show, :note, :data, :events
    class Encounter; attr_accessor :troop_id, :weight, :region_set; end; end
  class MapInfo; attr_accessor :name, :parent_id, :order, :expanded, :scroll_x, :scroll_y; end
  class Event; attr_accessor :id, :name, :x, :y, :pages
    class Page; attr_accessor :condition, :graphic, :move_type, :move_speed, :move_frequency, :move_route, :walk_anime, :step_anime, :direction_fix, :through, :priority_type, :trigger, :list
      class Condition; attr_accessor :switch1_valid, :switch2_valid, :variable_valid, :self_switch_valid, :item_valid, :actor_valid, :switch1_id, :switch2_id, :variable_id, :variable_value, :self_switch_ch, :item_id, :actor_id; end
      class Graphic; attr_accessor :tile_id, :character_name, :character_index, :direction, :pattern; end; end; end
  class EventCommand; attr_accessor :code, :indent, :parameters; def initialize(c = 0, i = 0, p = []); @code, @indent, @parameters = c, i, p; end; end
  class MoveRoute; attr_accessor :repeat, :skippable, :wait, :list; def initialize; @repeat = true; @skippable = false; @wait = false; @list = [RPG::MoveCommand.new]; end; end
  class MoveCommand; attr_accessor :code, :parameters; def initialize(c = 0, p = []); @code, @parameters = c, p; end; end
  class System; attr_accessor :game_title, :version_id, :japanese, :party_members, :currency_unit, :elements, :skill_types, :weapon_types, :armor_types, :switches, :variables, :boat, :ship, :airship, :title1_name, :title2_name, :opt_draw_title, :opt_use_midi, :opt_transparent, :opt_followers, :opt_slip_death, :opt_floor_death, :opt_display_tp, :opt_extra_exp, :window_tone, :title_bgm, :battle_bgm, :battle_end_me, :gameover_me, :sounds, :test_battlers, :test_troop_id, :start_map_id, :start_x, :start_y, :terms, :battleback1_name, :battleback2_name, :battler_name, :battler_hue, :edit_map_id
    class Vehicle; attr_accessor :character_name, :character_index, :bgm, :start_map_id, :start_x, :start_y; end
    class Terms; attr_accessor :basic, :params, :etypes, :commands; end
    class TestBattler; attr_accessor :actor_id, :level, :equips; end; end
  class AudioFile; attr_accessor :name, :volume, :pitch; def initialize(n = '', v = 100, p = 100); @name, @volume, @pitch = n, v, p; end; def play(*a); end; end
  class BGM < AudioFile; def self.stop; end; def self.fade(*a); end; def self.last; new; end; def replay; end; end
  class BGS < AudioFile; def self.stop; end; def self.fade(*a); end; def self.last; new; end; def replay; end; end
  class ME < AudioFile; def self.stop; end; def self.fade(*a); end; end
  class SE < AudioFile; def self.stop; end; end
end
# the light-weight versions defined in rgss_stub are replaced by the full ones
module Audio
  class << self
    %w[bgm_play bgm_stop bgm_fade bgm_pos bgs_play bgs_stop bgs_fade bgs_pos me_play me_stop me_fade se_play se_stop setup_midi].each { |m| define_method(m) { |*a| } }
  end
end
class RPG::UsableItem
  class Damage; def none?; @type == 0; end; def to_hp?; [1, 3, 5].include?(@type); end
    def to_mp?; [2, 4, 6].include?(@type); end; def recover?; [3, 4].include?(@type); end
    def drain?; [5, 6].include?(@type); end; def sign; recover? ? -1 : 1; end; def eval(a, b, v); [Kernel.eval(@formula), 0].max * sign rescue 0; end; end
end
class RPG::Class
  def exp_for_level(level)
    lv = level.to_f
    basis, extra, acc_a, acc_b = @exp_params.map { |v| v.to_f }
    (basis * (lv - 1) ** (0.9 + acc_a / 250) * lv * (lv + 1) / (6 + lv ** 2 / 50 / acc_b) + (lv - 1) * extra).round.to_i
  end
end
class RPG::Weapon; def performance; params[2] + params[4] + params.inject(0) { |sum, v| sum + v }; end; end
class RPG::Armor;  def performance; params[3] + params[5] + params.inject(0) { |sum, v| sum + v }; end; end
class RPG::Animation; def to_screen?; @position == 3; end; end
class Color; def self._load(s); r = s.unpack('E4'); new(*r); end; def _dump(l); to_a.pack('E4'); end; end
class Tone; def self._load(s); new(*s.unpack('E4')); end; def _dump(l); [@red, @green, @blue, @gray].pack('E4'); end; end
# Window.png's palette isn't needed for any check: every colour is white.
class Bitmap
  def get_pixel(x, y); Color.new(255, 255, 255, 255); end
end
class Sprite
  alias _full_init initialize
  def initialize(*a); _full_init(*a); @color = Color.new; @tone = Tone.new; @src_rect = Rect.new; @zoom_x = @zoom_y = 1.0; @angle = 0; @mirror = false; @blend_type = 0; @bush_depth = @wave_amp = 0; end
end
# A picture in the Graphics folder, by its name without the extension. Windows
# doesn't mind "Iconset" for "IconSet", so this doesn't either.
def same_name(n); n.to_s.dup.force_encoding('UTF-8').scrub.unicode_normalize.downcase; end
PICTURES = Hash.new { |h, dir| h[dir] = Hash[(Dir.children(dir) rescue []).sort.reverse.map { |f| [same_name(File.basename(f, '.*')), File.join(dir, f)] }] }
def picture_file(rel)
  PICTURES[File.join(GFX, File.dirname(rel))][same_name(File.basename(rel))]
end
class Bitmap
  alias _stub_init initialize
  def initialize(a, b = nil)
    if a.is_a?(String) && !File.exist?(a)
      rel = a.sub(%r{^Graphics/}, '')
      found = picture_file(rel)
      if found then a = found else return _stub_init(32, 32) end
    end
    _stub_init(a, b)
  end
end
class Bitmap
  def clear_rect(*a)
    a = a[0].to_a if a[0].is_a?(Rect)
    @ops << ['clear', *a]
  end
end
class Window
  def openness=(v); @openness = [[v.to_i, 0].max, 255].min; end
end
