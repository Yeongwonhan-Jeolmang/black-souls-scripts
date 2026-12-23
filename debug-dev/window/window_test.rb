# Borderless Fullscreen on real Windows calls (Wine). Started by run.sh.
#   ruby window_test.rb THREAD SCREEN
require 'socket'
SEP=ARGV[0]||'0'; DESK=ARGV[1]||'1920x1080'
P=TCPServer.new('127.0.0.1',0); PORT=P.addr[1]
EXE='Z:'+File.expand_path('../work/window/stand_in.exe',__dir__).gsub('/','\\')
MOD=File.expand_path('../../scripts/BorderlessFullscreen.rb',__dir__)
TMP=File.expand_path('../work/window',__dir__)
def spawn_win(x) Process.spawn({'WINEDEBUG'=>'-all'},"wine","explorer","/desktop=bs,#{DESK}",EXE,PORT.to_s,SEP,x.to_s,[:out,:err]=>TMP+'/wine.log'); P.accept end
class Conn; def initialize(s) @s=s end
 def call(dll,fn,types,*a) @s.write "#{dll}.dll #{fn} "+a.map{|v| v.is_a?(String) ? 'p'+v.unpack('H*')[0] : "i#{v}"}.join(' ')+"\n"; r=@s.gets.split(' ',-1); raise "nofn #{fn}" if r[0]=~/nofn/; o=r[1..-1]; a.each{|v| next unless v.is_a?(String); h=[o.shift.to_s.strip].pack('H*'); v.replace(h) unless v.frozen?}; r[0].to_i end
 def stat; @s.write "!stat\n"; @s.gets.split.map(&:to_i) end end
$ret={}
class Win32API; def initialize(d,f,*t) @d,@f=d,f end; def call(*a) $log&.push(@f); v=$game.call(@d,@f,nil,*a.map{|x|x.is_a?(String)&&x.frozen? ? x.dup : x}); $ret[@f]=v; v end end
module Graphics; def self.width;640;end; def self.height;480;end end
module Input; def self.update;end end
$game=Conn.new(spawn_win(300)); 
$ok=true; def check(n,c,x=nil) puts "#{c ? 'PASS' : 'FAIL'}  #{n}#{x&&!c ? "  #{x.inspect}":''}"; $ok&&=c end
def frames(n=35) n.times{Input.update; sleep 0.004} end
class Module; def set(k,v) send(:remove_const,k); const_set(k,v) end end
eval File.read(MOD,encoding:'UTF-8'); B=BorderlessFullscreen
class << B; alias u0 update; def update; u0; if @failed&&!$said; $said=1; end; end; def err; @failed; end; end
if ENV['DBG'] then src=File.read(MOD).sub("@failed = true","(p $!, $!.backtrace.first(4)); @failed = true"); $VERBOSE=nil; Object.send(:remove_const,:BorderlessFullscreen); module Input; class << self; def update;end;end;end; eval src; B2=BorderlessFullscreen; Object.send(:remove_const,:B); B=B2 end
def key(c,*k) k.each{|v| c.call('user32','keybd_event',nil,v,0,0,0)}; k.reverse.each{|v| c.call('user32','keybd_event',nil,v,0,2,0)}; sleep 0.25 end
W=$game.stat[0]; def seen(n,mid=true,side=:black) sleep 0.3; g=lambda{|x,y| `import -window root -crop 1x1+#{x}+#{y} txt:- | tail -1`[/#[0-9A-F]+/]}; a,b=g[$mw/2,$mh/2],g[$mw-20,$mh-200]; check "drawn: #{n}", (a=~/\A#FA/ ? true : false)==mid && (side==:black ? b=~/\A#0+\z/ : side==:game ? b=~/\A#C8/ : b=~/\A#25/), [a,b] end; def shot(n) system("import -window root #{TMP}/#{n}.png 2>/dev/null") end
sleep 1.5; $game.call('user32','SetForegroundWindow',nil,W); sleep 0.5; frames
before=B.rect(W); st=B.style(-16)
check "started (#{SEP=='1' ? 'script and window on different threads' : 'same thread'})", !B.instance_variable_get(:@failed)
fg=$game.call('user32','GetForegroundWindow',nil); check "game has focus", fg==W, [fg,W]
res0=[0,1].map{|i|$game.call('user32','GetSystemMetrics',nil,i)}
key($game,0x12,0x0D); frames
check "Alt+Enter: fullscreen", B.full?; check "the game's own fullscreen never saw it", $game.stat[1]==0, $game.stat
mw,mh=res0; $mw,$mh=mw,mh; $wide=mw*480>mh*640; S=$wide ? :black : :game; e=mw*480>mh*640 ? [(mw-mh*640/480)/2,0,mh*640/480,mh] : [0,(mh-mw*480/640)/2,mw,mw*480/640]
check "window fills the screen in 4:3 #{B.rect(W).inspect}", B.rect(W)==e, e
cr=[0,0,0,0].pack('l4'); $game.call('user32','GetClientRect',nil,W,cr); check "no border", cr.unpack('l4')[2,2]==e[2,2], cr.unpack('l4')
bk=B.instance_variable_get(:@back); check "black window covers the screen, right behind the game", bk && B.rect(bk)==[0,0,mw,mh] && $game.call('user32','GetWindow',nil,W,2)==bk, bk&&B.rect(bk)
check "resolution unchanged", res0==[0,1].map{|i|$game.call('user32','GetSystemMetrics',nil,i)}
check "taskbar object works", B.instance_variable_get(:@bar).to_i!=0
dc=$game.call('user32','GetDC',nil,0); px=[[100,540],[mw-100,900]].map{|x,y| $game.call('gdi32','GetPixel',nil,dc,x,y)}; (mw*480>mh*640) && check("the sides are black", px==[0,0], px)
seen 'fullscreen',true,S; wfp=$game.call('user32','WindowFromPoint',nil,mw/2,mh/2); cpx=$game.call('gdi32','GetPixel',nil,dc,mw/2,mh/2); check "the game is what's on top in the middle", wfp==W, [wfp,W,cpx]
sleep 0.3; shot("full#{SEP}")
other=Conn.new(spawn_win(-1)); sleep 1.2; o=other.stat[0]; other.call('user32','SetForegroundWindow',nil,o); sleep 0.4
check "other program in front", $game.call('user32','GetForegroundWindow',nil)==o
key(other,0x12,0x0D)
check "with the game's scripts stopped, Alt+Enter reaches the other program", other.stat[1]==1, other.stat
shot("other#{SEP}")
$game.call('user32','SetForegroundWindow',nil,W); sleep 0.4; frames(40)
seen "back from the other program",true,S
check "still fullscreen after coming back, black right behind", B.full? && B.rect(W)==e && $game.call('user32','GetWindow',nil,W,2)==bk
key($game,0x12,0x0D); frames
check "Alt+Enter again: the old window back", !B.full? && B.rect(W)==before && B.style(-16)==st, [B.rect(W),before,B.style(-16).to_s(16),st.to_s(16)]
seen "a window again",false,:desk
check "black window gone", $game.call('user32','IsWindowVisible',nil,bk)==0
5.times{key($game,0x12,0x0D); frames(3)}; check "five more times", B.full? && $game.stat[1]==0
$game.call('user32','ShowWindow',nil,W,6); sleep 0.4; bk=B.instance_variable_get(:@back); check "minimized: black window hides", $game.call('user32','IsWindowVisible',nil,bk)==0; frames
$game.call('user32','ShowWindow',nil,W,9); $game.call('user32','SetForegroundWindow',nil,W); sleep 0.4; frames(40)
seen "restored",true,S
check "restored: both back", $game.call('user32','IsWindowVisible',nil,bk)==1 && B.rect(W)==e, B.rect(W)
$VERBOSE=nil; B.set(:KEEP_SHAPE,false); frames(40); check "stretched: covers everything, no black window", B.rect(W)==[0,0,mw,mh] && !B.instance_variable_get(:@back)
seen "stretched",true,:game; B.set(:KEEP_SHAPE,true); frames(40); seen "its shape again",true,S; check "...and back to its shape", B.rect(W)==e
key($game,0x0D); check "plain Enter still works", $game.stat[2]>=1
B.set(:ENABLED,false); frames(40); sleep 0.2; check "switched off: a normal window again", !B.full? && B.rect(W)==before
key($game,0x12,0x0D); check "...and Alt+Enter is the game's own again", $game.stat[1]==1, $game.stat
B.set(:ENABLED,true); frames(40); sleep 0.2; key($game,0x12,0x0D); frames; check "switched on again", B.full? && $game.stat[1]==1
$log=[]; 300.times{Input.update}; puts "      calls in 300 frames: #{$log.size}, #{$log.uniq.inspect}"
check "no errors", !B.instance_variable_get(:@failed)
puts $ok ? "ALL PASSED" : "SOME FAILED"
exit($ok ? 0 : 1)
