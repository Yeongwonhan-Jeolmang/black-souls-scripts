#==============================================================================
# ** Borderless Fullscreen                    BLACK SOULS mod (VX Ace)
#==============================================================================
#
#  WHAT IT DOES
#    Alt+Enter makes the game fill the screen as a window without a border.
#    Your screen keeps its resolution, so other windows stay as they are and
#    you can switch to them with Alt+Tab. Alt+Enter again goes back.
#
#    The game's own Alt+Enter changes the whole screen to 640x480. That one
#    is blocked while this is on.
#
#  GOOD TO KNOW
#    - The picture keeps its shape, with black at the sides. KEEP_SHAPE =
#      false stretches it over the whole screen instead.
#    - It uses the screen the game's window is on.
#    - If the game already starts in the old fullscreen: press F1 in the game
#      and turn off "Launch in Full Screen". That box counts for every RPG
#      Maker VX Ace game on your computer.
#
#  INSTALL
#    Insert a new slot directly ABOVE "Main" (the very last script), and
#    above "Mod Menu" if you use it. Works on its own; the Mod Menu is
#    optional.
#
#==============================================================================

module BorderlessFullscreen
  #============================================================================
  # SETTINGS  (the Mod Menu can also change these in-game)
  #============================================================================

  ENABLED          = true   # false = Alt+Enter works as it did before
  START_FULLSCREEN = false  # true = the game starts in borderless fullscreen
  KEEP_SHAPE       = true   # false = stretch the picture over the whole screen

  #============================================================================
  # End of settings. Nothing below needs editing.
  #============================================================================

  # Reads a setting: from the Mod Menu if it's installed, else from above.
  def self.opt(name)
    defined?(ModSettings) ? ModSettings.opt(self, name) : const_get(name)
  end

  CHECK_EVERY = 30        # frames between looks at the window and settings
  HOTKEY_ID   = 0x5342    # any number of our own
  MSG_ON      = 0xBFF1    # messages of our own to the game's window
  MSG_OFF     = 0xBFF2
  MSG_MAKE    = 0xBFF3
  BORDER      = 0x00CF0000   # window styles: caption, frame, system menu, buttons
  EDGES       = 0x00000301   # the same for the extended style

  #--------------------------------------------------------------------------
  # * Windows functions, looked up the first time they're used
  #--------------------------------------------------------------------------
  @api = {}
  def self.api(dll, name, *args)
    types = args.map { |a| a.is_a?(String) ? 'p' : 'l' }.join
    @api[[name, types]] ||= Win32API.new(dll, name, types, 'l')
    @api[[name, types]].call(*args.map { |a| a.is_a?(String) ? a : signed(a) })
  end

  def self.user(name, *args);   api('user32', name, *args);   end
  def self.kernel(name, *args); api('kernel32', name, *args); end

  def self.signed(n)
    n &= 0xFFFFFFFF
    n > 0x7FFFFFFF ? n - 0x100000000 : n
  end

  def self.unsigned(n); n & 0xFFFFFFFF; end

  #--------------------------------------------------------------------------
  # * Every frame
  #--------------------------------------------------------------------------
  def self.update
    return if @failed
    start unless @window
    @frame = (@frame || 0) + 1
    if pressed?
      @full ? leave : enter
    elsif @frame % CHECK_EVERY == 0
      look
    end
  rescue StandardError, ScriptError
    @failed = true        # leave the game alone rather than trip every frame
  end

  def self.start
    @window = find_window or raise "no window"
    listen
    switch(opt(:ENABLED))
    enter if @on && opt(:START_FULLSCREEN)
  end

  def self.look
    switch(opt(:ENABLED)) if @on != !!opt(:ENABLED)
    return if !@full || user('IsIconic', @window) != 0
    fit if rect(@window) != target    # the screen or a setting changed
    user('SetWindowPos', @back, @window, 0, 0, 0, 0, 0x4013) if @back && user('GetWindow', @window, 2) != @back
  end

  # The game's window. Another RPG Maker game may be running, so it has to be
  # one of ours.
  def self.find_window
    mine, w = kernel('GetCurrentProcessId'), 0
    20.times do
      w = user('FindWindowExA', 0, w, "RGSS Player\0", 0)
      return nil if w == 0
      pid = [0].pack('L')
      user('GetWindowThreadProcessId', w, pid)
      return w if pid.unpack('L')[0] == unsigned(mine)
    end
    nil
  end

  #--------------------------------------------------------------------------
  # * In and out
  #--------------------------------------------------------------------------
  def self.enter
    @was = [style(-16), style(-20), rect(@window)]
    @full = true
    fit
    taskbar(true)
    user('SetForegroundWindow', @window)
  end

  def self.leave
    @full = false
    drop_back
    taskbar(false)
    look, edges, (x, y, w, h) = @was
    set_style(-16, look)
    set_style(-20, edges)
    user('SetWindowPos', @window, 0, x, y, w, h, 0x0064)   # frame changed, show, keep the order
  end

  def self.fit
    set_style(-16, (style(-16) & ~BORDER) | 0x80000000)
    set_style(-20, style(-20) & ~EDGES)
    x, y, w, h = target
    target == screen ? drop_back : put_back
    user('SetWindowPos', @window, 0, x, y, w, h, 0x0460)     # on top of the black
  end

  # Where the window goes: the whole screen, or as much of it as the shape allows.
  def self.target
    x, y, w, h = screen
    return [x, y, w, h] unless opt(:KEEP_SHAPE)
    gw, gh = Graphics.width, Graphics.height
    if w * gh > h * gw
      fw, fh = h * gw / gh, h
    else
      fw, fh = w, w * gh / gw
    end
    [x + (w - fw) / 2, y + (h - fh) / 2, fw, fh]
  end

  # The screen the window is on.
  def self.screen
    info = [40, 0, 0, 0, 0, 0, 0, 0, 0, 0].pack('l10')
    user('GetMonitorInfoA', user('MonitorFromWindow', @window, 2), info)
    l, t, r, b = info.unpack('l10')[1, 4]
    [l, t, r - l, b - t]
  end

  def self.rect(window)
    r = [0, 0, 0, 0].pack('l4')
    user('GetWindowRect', window, r)
    l, t, right, bottom = r.unpack('l4')
    [l, t, right - l, bottom - t]
  end

  def self.style(which);            unsigned(user('GetWindowLongA', @window, which)); end
  def self.set_style(which, value); user('SetWindowLongA', @window, which, value);    end

  #--------------------------------------------------------------------------
  # * The black behind the game: a window that can't be clicked or picked.
  #--------------------------------------------------------------------------
  def self.put_back
    x, y, w, h = screen
    user('SendMessageA', @window, MSG_MAKE, 0, 0) if peek(12) == 0
    @back = peek(12)
    return @back = nil if @back == 0
    user('SetWindowPos', @back, 0, x, y, w, h, 0x0050)
    poke(4, @back)
  end

  def self.drop_back
    return unless @back
    poke(4, 0)
    user('ShowWindowAsync', @back, 0)
    @back = nil
  end

  #--------------------------------------------------------------------------
  # * Tell the taskbar that this window counts as fullscreen, so it moves out
  #   of the way while you're in the game and comes back when you aren't.
  #   (ITaskbarList2::MarkFullscreenWindow)
  #--------------------------------------------------------------------------
  def self.taskbar(full)
    unless @bar
      api('ole32', 'CoInitialize', 0)
      out = [0].pack('L')
      id  = ['44F3FD566DFDD011958A006097C9A090'].pack('H*')
      kind = ['95492D603AB19B42A66E1935E44F4317'].pack('H*')
      made = api('ole32', 'CoCreateInstance', id, 0, 1, kind, out)
      @bar = made == 0 ? out.unpack('L')[0] : 0
      call_object(@bar, 3) if @bar != 0     # HrInit
    end
    call_object(@bar, 8, @window, full ? 1 : 0) if @bar != 0
  rescue StandardError, ScriptError
    @bar = 0              # fullscreen works without it
  end

  # Calls a method of a Windows object by its place in the object's list.
  def self.call_object(object, number, *args)
    at = @memory + 0x200
    args.each_with_index { |a, i| write(at + i * 16, [3, 0, a, 0].pack('LLlL')) }
    write(at + 0x80, args.map { 3 }.pack('S*') + "\0" * 8)
    write(at + 0xA0, (0...args.size).map { |i| at + i * 16 }.pack('L*') + "\0" * 8)
    api('oleaut32', 'DispCallFunc', object, number * 4, 4, 3, args.size, at + 0x80, at + 0xA0, at + 0xC0)
  end

  #--------------------------------------------------------------------------
  # * Alt+Enter. RPG Maker stops running scripts while you're in another
  #   window, so this part has to work without them: a few steps of machine
  #   code in front of the window's own message handler.
  #     - in the game:     Alt+Enter is ours, and counted
  #     - somewhere else:  Alt+Enter is given back to the other programs
  #     - minimized:       the black window hides too
  #     - it also makes the black window, so both belong together
  #   Memory: +0 count, +4 black window in use, +8 switched on?, +12 black
  #   window, +0x10 code, +0x200 room for call_object, +0x300 a name
  #--------------------------------------------------------------------------
  def self.listen
    @memory = unsigned(kernel('VirtualAlloc', 0, 0x1000, 0x3000, 0x40))
    raise "no memory" if @memory == 0
    wide = user('IsWindowUnicode', @window) != 0 ? 'W' : 'A'
    old  = unsigned(user('GetWindowLong' + wide, @window, -4))
    raise "no handler" if old == 0
    # what the black window is: Windows' own handling, a black background
    @program = kernel('GetModuleHandleA', 0)
    write(@memory + 0x300, "BlackSoulsBackdrop\0")
    api('user32', 'RegisterClassA', [0x4000, address('user32', 'DefWindowProcA'), 0, 0, unsigned(@program), 0,
                                     unsigned(user('LoadCursorA', 0, 32512)), unsigned(api('gdi32', 'GetStockObject', 4)),
                                     0, @memory + 0x300].pack('L10'))
    write(@memory + 0x10, code(old))
    user('SetWindowLong' + wide, @window, -4, @memory + 0x10)
  end

  def self.address(dll, name)
    a = unsigned(kernel('GetProcAddress', kernel('GetModuleHandleA', dll + "\0"), name + "\0"))
    a == 0 ? raise(name) : a
  end

  # [bytes...] with :names for places, [:to, name] and [:far, name] for jumps.
  def self.code(old)
    count, back, on, made = [@memory, @memory + 4, @memory + 8, @memory + 12].map { |a| [a].pack('L').bytes.to_a }
    num  = lambda { |n| [n].pack('L').bytes.to_a }
    call = lambda { |name| [0xB8] + num[address('user32', name)] + [0xFF, 0xD0] }
    parts = [
      0x8B, 0x44, 0x24, 0x08,                                  # eax = message
      0x3D, num[0x312], 0x74, [:to, :hotkey],
      0x3D, num[8], 0x74, [:to, :away],                        # focus lost
      0x3D, num[MSG_OFF], 0x74, [:to, :away],
      0x3D, num[7], 0x74, [:to, :here],                        # focus back
      0x3D, num[MSG_ON], 0x74, [:to, :here],
      0x3D, num[5], 0x74, [:to, :size],
      0x3D, num[MSG_MAKE], 0x0F, 0x84, [:far, :make],
      :pass, 0x68, num[old], 0xC3,                             # on to the game's own
      :hotkey, 0x81, 0x7C, 0x24, 0x0C, num[HOTKEY_ID], 0x75, [:to, :pass],
      0xFF, 0x05, count, 0x31, 0xC0, 0xC2, 0x10, 0x00,         # count it, done
      :away, 0x68, num[HOTKEY_ID], 0xFF, 0x74, 0x24, 0x08, call['UnregisterHotKey'],
      0xEB, [:to, :pass],
      :size, 0x83, 0x7C, 0x24, 0x0C, 0x01, 0x75, [:to, :pass], # minimized?
      0x83, 0x3D, back, 0x00, 0x74, [:to, :pass],
      0x6A, 0x00, 0xFF, 0x35, back, call['ShowWindowAsync'],
      0xEB, [:to, :pass],
      :here, 0x83, 0x3D, on, 0x00, 0x74, [:to, :end],
      0x6A, 0x0D, 0x6A, 0x01, 0x68, num[HOTKEY_ID], 0xFF, 0x74, 0x24, 0x10, call['RegisterHotKey'],
      0x83, 0x3D, back, 0x00, 0x74, [:to, :end],               # black window right behind
      0x68, num[0x4053], 0x6A, 0, 0x6A, 0, 0x6A, 0, 0x6A, 0, 0xFF, 0x74, 0x24, 0x18, 0xFF, 0x35, back, call['SetWindowPos'],
      :end, 0x68, num[old], 0xC3,
      :make, 0x6A, 0, 0x68, num[unsigned(@program)], [0x6A, 0] * 6,
      0x68, num[0x88000000], 0x6A, 0,                          # popup, disabled;
      0x68, num[@memory + 0x300], 0x68, num[0x08000080],       # no activation, not on the taskbar
      call['CreateWindowExA'], 0xA3, made, 0x31, 0xC0, 0xC2, 0x10, 0x00,
    ]
    jump  = lambda { |p| p.is_a?(Array) && p[0].is_a?(Symbol) }
    parts = parts.map { |p| p.is_a?(Array) && !jump[p] ? p : [p] }.flatten(1)
    places, at = {}, 0
    parts.each { |p| p.is_a?(Symbol) ? places[p] = at : at += (jump[p] && p[0] == :far ? 4 : 1) }
    bytes = []
    parts.each do |p|
      if p.is_a?(Symbol) then next
      elsif !jump[p]     then bytes << p
      elsif p[0] == :far then bytes.concat(num[unsigned(places[p[1]] - bytes.size - 4)])
      else
        by = places[p[1]] - bytes.size - 1
        raise "jump too long" unless by.between?(-128, 127)
        bytes << (by & 0xFF)
      end
    end
    bytes.pack('C*')
  end

  def self.switch(on)
    leave if @full && !on
    @on = !!on
    poke(8, @on ? 1 : 0)
    focused = user('GetForegroundWindow') == @window
    user('PostMessageA', @window, @on && focused ? MSG_ON : MSG_OFF, 0, 0)
  end

  # Was Alt+Enter pressed since the last look?
  def self.pressed?
    n = peek(0)
    new = n != (@count || 0)
    @count = n
    new && @on
  end

  def self.write(at, bytes); kernel('RtlMoveMemory', at, bytes, bytes.size); end
  def self.poke(at, n);      write(@memory + at, [unsigned(n)].pack('L'));   end

  def self.peek(at)
    n = [0].pack('L')
    kernel('RtlMoveMemory', n, @memory + at, 4)
    n.unpack('L')[0]
  end

  def self.full?; !!@full; end
end

#==============================================================================
# ** Hooks
#==============================================================================
class << Input
  alias borderless_input_update update
  def update
    borderless_input_update
    BorderlessFullscreen.update
  end
end
