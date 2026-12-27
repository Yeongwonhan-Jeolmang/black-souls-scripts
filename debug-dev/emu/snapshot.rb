# Saves what's on the screen in the stand-in, for tools/preview.py to draw:
# windows, sprites and every picture they're made from, in the right order.
#
#   Snapshot.save("folder/name.json")
require 'json'
require 'zlib'

module Snapshot
  # Everything the engine would show, the furthest back first.
  def self.items(without = [])
    list = ($SPRITES + $WINDOWS - without).reject { |o| o.disposed? || o.visible == false || (o.viewport && (o.viewport.visible == false || (o.viewport.disposed? rescue false))) }
    list = list.select { |o| o.is_a?(Window) ? o.openness > 0 && o.width > 0 && o.height > 0 : o.bitmap && !o.bitmap.disposed? && o.opacity.to_i > 0 }
    # What's in a viewport goes where the viewport is.
    list.each_with_index.sort_by { |o, i| v = o.viewport; [v ? v.z.to_i : o.z.to_i, v ? 1 : 0, v ? o.z.to_i : 0, i] }.map(&:first)
  end

  def self.save(file, area = nil, without = [])
    @used = {}
    out = items(without).map { |o| o.is_a?(Window) ? window(o) : sprite(o) }
    File.write(file, JSON.dump(items: out, bitmaps: @used, area: area))
  end

  def self.place(o)
    v = o.viewport
    return { x: o.x, y: o.y } unless v
    { x: o.x + v.rect.x - v.ox.to_i, y: o.y + v.rect.y - v.oy.to_i, clip: v.rect.to_a }
  end

  def self.window(w)
    { kind: 'window', name: w.class.name, w: w.width, h: w.height, ox: w.ox, oy: w.oy, open: w.openness, opacity: w.opacity, back: w.back_opacity,
      pad: w.padding, cursor: w.cursor_rect.to_a, contents: bitmap(w.contents), skin: w.windowskin && bitmap(w.windowskin) }.merge(place(w))
  end

  def self.sprite(s)
    r = s.src_rect.to_a
    r = [0, 0, s.bitmap.width, s.bitmap.height] if r[2] <= 0 || r[3] <= 0
    { kind: 'sprite', name: s.class.name, ox: s.ox, oy: s.oy, zx: s.zoom_x || 1, zy: s.zoom_y || 1, opacity: s.opacity, src: r, mirror: !!s.mirror, blend: s.blend_type.to_i,
      bitmap: bitmap(s.bitmap) }.merge(place(s))
  end

  # A bitmap and the ones it was painted from, by number.
  def self.bitmap(b)
    return nil unless b
    unless @used[b.id]
      @used[b.id] = { w: b.width, h: b.height, file: b.file && File.expand_path(b.file), ops: b.ops }
      b.ops.each { |o| from = o[0] == 'blt' ? o[3] : o[0] == 'sblt' ? o[2] : nil; bitmap($BITMAPS[from]) if from }
    end
    b.id
  end

  # Reads the pixels of a PNG (8 bits a channel, not interlaced), so text gets
  # the colours of the game's Window.png. [width, bytes per pixel, rows, palette, alphas]
  def self.png(file)
    @png ||= {}
    @png[file] ||= begin
      data = File.binread(file)
      at, packed, pal, alpha, head = 8, ''.b, nil, nil, nil
      while at < data.size
        size, type = data[at, 8].unpack('Na4')
        body = data[at + 8, size]
        case type
        when 'IHDR' then head = body.unpack('NNCCCCC')
        when 'PLTE' then pal = body.bytes.each_slice(3).to_a
        when 'tRNS' then alpha = body.bytes
        when 'IDAT' then packed << body
        end
        at += size + 12
      end
      w, h, depth, kind, _, _, laced = head
      raise "can't read #{file}" if depth != 8 || laced != 0
      n   = { 0 => 1, 2 => 3, 3 => 1, 4 => 2, 6 => 4 }[kind]
      raw = Zlib::Inflate.inflate(packed).bytes
      old = Array.new(w * n, 0)
      rows = (0...h).map do |y|
        line = raw[y * (w * n + 1), w * n + 1]
        how  = line.shift
        line.each_index do |i|
          a, b, c = i < n ? 0 : line[i - n], old[i], i < n ? 0 : old[i - n]
          add = case how
                when 1 then a
                when 2 then b
                when 3 then (a + b) / 2
                when 4 then [[(b - c).abs, 0, a], [(a - c).abs, 1, b], [(a + b - 2 * c).abs, 2, c]].min[2]
                else 0
                end
          line[i] = (line[i] + add) & 255
        end
        old = line
      end
      [w, n, rows, pal, alpha, kind]
    end
  end

  def self.pixel(file, x, y)
    w, n, rows, pal, alpha, kind = png(file)
    return Color.new(0, 0, 0, 0) unless rows[y] && x < w
    v = rows[y][x * n, n]
    case kind
    when 3 then Color.new(*pal[v[0]], alpha && alpha[v[0]] || 255)
    when 0 then Color.new(v[0], v[0], v[0])
    when 4 then Color.new(v[0], v[0], v[0], v[1])
    else        Color.new(*v)
    end
  end

  # Room for an enemy whose picture isn't there (the game keeps them packed).
  def self.stand_in(b, name)
    b.fill_rect(20, 0, 80, 150, Color.new(70, 76, 88, 230))
    b.fill_rect(0, 50, 120, 60, Color.new(70, 76, 88, 230))
  end
end

class Bitmap
  alias snapshot_get_pixel get_pixel
  def get_pixel(x, y)
    @file && @file =~ /\.png\z/i ? Snapshot.pixel(@file, x, y) : snapshot_get_pixel(x, y)
  rescue RuntimeError
    snapshot_get_pixel(x, y)
  end

  alias snapshot_init initialize
  def initialize(a, b = nil)
    missing = a.is_a?(String) && a =~ /Battlers\// && !File.exist?(a) && picture_file(a.sub(%r{^Graphics/}, '')).nil?
    missing ? snapshot_init(120, 150) : snapshot_init(a, b)
    Snapshot.stand_in(self, a) if missing
  end
end
