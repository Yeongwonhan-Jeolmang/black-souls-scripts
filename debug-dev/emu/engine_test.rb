# The stand-in for the RPG Maker engine, checked against the engine's
# documentation (the RGSS3 reference). The other tests are only worth
# something if this passes: once, the stand-in said no skill could be aimed
# at an enemy, and nothing noticed.
require_relative 'harness'

puts "Everything the reference lists is there"
MEMBERS = {
  'Bitmap'   => %w[dispose disposed? width height rect blt stretch_blt fill_rect gradient_fill_rect clear clear_rect get_pixel set_pixel hue_change blur radial_blur draw_text text_size font font=],
  'Color'    => %w[set red green blue alpha red= green= blue= alpha=],
  'Font'     => %w[name size bold italic outline shadow color out_color name= size= bold= italic= outline= shadow= color= out_color=],
  'Rect'     => %w[set empty x y width height x= y= width= height=],
  'Sprite'   => %w[dispose disposed? flash update width height bitmap src_rect viewport visible x y z ox oy zoom_x zoom_y angle wave_amp wave_length wave_speed wave_phase mirror bush_depth bush_opacity opacity blend_type color tone],
  'Plane'    => %w[dispose disposed? bitmap viewport visible z ox oy zoom_x zoom_y opacity blend_type color tone],
  'Table'    => %w[resize [] []= xsize ysize zsize],
  'Tilemap'  => %w[dispose disposed? update bitmaps map_data flash_data flags viewport visible ox oy],
  'Tone'     => %w[set red green blue gray],
  'Viewport' => %w[dispose disposed? flash update rect visible z ox oy color tone],
  'Window'   => %w[dispose disposed? update move open? close? windowskin contents viewport cursor_rect active visible arrows_visible pause x y width height z ox oy padding padding_bottom opacity back_opacity contents_opacity openness tone],
}
MEMBERS.each do |name, list|
  no = list.reject { |m| Object.const_get(name).method_defined?(m) }
  check "#{name}#{': missing ' + no.join(', ') unless no.empty?}", no.empty?
end
{ Graphics => %w[update wait fadeout fadein freeze transition snap_to_bitmap frame_reset width height resize_screen play_movie frame_rate frame_count brightness],
  Input    => %w[update press? trigger? repeat? dir4 dir8],
  Audio    => %w[setup_midi bgm_play bgm_stop bgm_fade bgm_pos bgs_play bgs_stop bgs_fade bgs_pos me_play me_stop me_fade se_play se_stop] }.each do |mod, list|
  no = list.reject { |m| mod.respond_to?(m) }
  check "#{mod}#{': missing ' + no.join(', ') unless no.empty?}", no.empty?
end

# Everything in the data files can be read. The game was once converted from
# older versions of RPG Maker, which left some that VX Ace doesn't know.
OLD = %w[RPG::Animation::Timing#condition RPG::Enemy#hit RPG::Enemy#eva RPG::State#release_by_damage RPG::System#_ RPG::System#magic_number]
seen, no = {}, {}
look = lambda do |o|
  next if [nil, true, false].include?(o) || o.is_a?(Numeric) || o.is_a?(String) || o.is_a?(Symbol) || o.is_a?(Table) || o.is_a?(Color) || o.is_a?(Tone) || seen[o.__id__]
  seen[o.__id__] = true
  next o.each(&look) if o.is_a?(Array)
  next o.each { |k, v| look[k]; look[v] } if o.is_a?(Hash)
  o.instance_variables.each { |v| n = v.to_s[1..-1]; no["#{o.class}##{n}"] = true unless o.respond_to?(n); look[o.instance_variable_get(v)] }
end
%w[Actors Armors Classes CommonEvents Enemies Items Map010 Map027 MapInfos Skills States System Tilesets Troops Weapons].each { |f| o = load_data("Data/#{f}.rvdata2"); look[o]; (@keep ||= []) << o }
check "everything in the game's data files can be read#{': ' + (no.keys - OLD).inspect unless (no.keys - OLD).empty?}", (no.keys - OLD).empty? && seen.size > 10_000

puts "Skills and items"
def yes(attribute, range, method)
  range.select { |v| s = RPG::Skill.new; s.send("#{attribute}=", v); s.send(method) }
end
{ :for_opponent? => (1..6).to_a, :for_friend? => (7..11).to_a, :for_dead_friend? => [9, 10], :for_user? => [11], :for_one? => [1, 3, 7, 9, 11],
  :for_random? => [3, 4, 5, 6], :for_all? => [2, 8, 10], :need_selection? => [1, 7, 9] }.each { |m, want| got = yes(:scope, 0..11, m); check "#{m} for targets #{want.inspect}#{', not ' + got.inspect if got != want}", got == want }
s = RPG::Skill.new; check "number_of_targets", (0..11).map { |v| s.scope = v; s.number_of_targets } == [0, 0, 0, 1, 2, 3, 4, 0, 0, 0, 0, 0]
{ :battle_ok? => [0, 1], :menu_ok? => [0, 2] }.each { |m, want| check m.to_s, yes(:occasion, 0..3, m) == want }
{ :certain? => [0], :physical? => [1], :magical? => [2] }.each { |m, want| check m.to_s, yes(:hit_type, 0..2, m) == want }
d = RPG::UsableItem::Damage.new
{ :none? => [0], :to_hp? => [1, 3, 5], :to_mp? => [2, 4, 6], :recover? => [3, 4], :drain? => [5, 6] }.each { |m, want| check "damage #{m}", (0..6).select { |t| d.type = t; d.send(m) } == want }
d.formula = "a * 2 - b + v[1]"; d.type = 1; check "a formula", d.eval(10, 5, [0, 7]) == 22
d.type = 3; check "  is negative for healing", d.eval(10, 5, [0, 7]) == -22
d.type = 1; check "  never goes below 0", d.eval(1, 50, [0, 0]) == 0
d.formula = "a.no_such_thing"; check "  is 0 when it goes wrong", d.eval(1, 1, [0]) == 0
i = RPG::Item.new; check "key items", (1..3).select { |v| i.itype_id = v; i.key_item? } == [2]

puts "The rest"
c = RPG::Class.new; c.exp_params = [30, 20, 30, 30]
check "experience for levels 1 to 4: #{(1..4).map { |l| c.exp_for_level(l) }.inspect}", c.exp_for_level(1) == 0 && (2..99).all? { |l| lv = l.to_f; c.exp_for_level(l) == (30 * (lv - 1)**1.02 * lv * (lv + 1) / (6 + lv * lv / 1500) + (lv - 1) * 20).round }
w = RPG::Weapon.new; w.params = [1, 2, 3, 4, 5, 6, 7, 8]; a = RPG::Armor.new; a.params = w.params
check "how good a weapon or armor is", w.performance == 36 + 3 + 5 && a.performance == 36 + 4 + 6
k = Color.new(300, -5, 20); check "colours stay between 0 and 255", k.to_a == [255, 0, 20, 255] && (k.red = 999; k.red == 255) && Color.new.to_a == [0, 0, 0, 0]
r = Rect.new(1, 2, 3, 4); r.set(Rect.new(5, 6, 7, 8)); check "rectangles", r == Rect.new(5, 6, 7, 8) && (r.empty; r.to_a == [0, 0, 0, 0])
t = Table.new(3, 2); t[2, 1] = 9; check "tables: 0 at first, nil outside", t[0, 0] == 0 && t[2, 1] == 9 && t[3, 0].nil? && t[0, 2].nil? && (t.resize(1); t.xsize == 1)
v = Viewport.new(Rect.new(10, 20, 30, 40)); check "viewports take a rectangle or four numbers", v.rect.to_a == [10, 20, 30, 40] && Viewport.new(1, 2, 3, 4).rect.to_a == [1, 2, 3, 4] && v.visible
n = Window.new(0, 0, 100, 80); n.openness = 400; check "windows: open between 0 and 255", n.openness == 255 && n.open? && (n.openness = -1; n.close?)
b = Bitmap.new(50, 20); check "bitmaps know their size, and how wide text is", b.rect.to_a == [0, 0, 50, 20] && b.text_size("Souls").is_a?(Rect) && b.text_size("Souls!").width > b.text_size("Souls").width
p1 = Sprite.new; check "sprites start at normal size, seen, not turned", [p1.zoom_x, p1.zoom_y, p1.opacity, p1.angle, p1.mirror, p1.visible] == [1.0, 1.0, 255, 0, false, true]
check "movement and page defaults", RPG::MoveRoute.new.list.size == 1 && RPG::EventCommand.new.code == 0
finish
