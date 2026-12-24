#define UNICODE
#include <winsock2.h>
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
// A stand-in for the game's window. It runs the Windows calls that
// window_test.rb sends over a socket, so the mod's Ruby meets real Windows.
// stand_in.exe PORT THREAD X   (THREAD 1: calls come from another thread;
// X -1: be some other program instead; a 4th argument: start in the old
// 640x480 fullscreen)
static HWND win; static volatile LONG native, enter, msgs; static int separate; static SOCKET so;
static CRITICAL_SECTION cs; static HANDLE want, done; static char line[65536], reply[70000];
// RPG Maker's own fullscreen: the whole screen at 640x480
static int old, game; static RECT was;
static void old_fullscreen(HWND h){ old=!old;
  if(old){ DEVMODEW d={0}; d.dmSize=sizeof d; d.dmPelsWidth=640; d.dmPelsHeight=480; d.dmFields=DM_PELSWIDTH|DM_PELSHEIGHT; GetWindowRect(h,&was);
    ChangeDisplaySettingsW(&d,CDS_FULLSCREEN); SetWindowLongW(h,GWL_STYLE,0x94000000); SetWindowPos(h,HWND_TOP,0,0,640,480,SWP_FRAMECHANGED); }
  else { ChangeDisplaySettingsW(0,0); SetWindowLongW(h,GWL_STYLE,0x14CA0000); SetWindowPos(h,HWND_TOP,was.left,was.top,was.right-was.left,was.bottom-was.top,SWP_FRAMECHANGED); } }
LRESULT CALLBACK proc(HWND h, UINT m, WPARAM w, LPARAM l){
  msgs++;
  if(m==WM_SYSKEYDOWN && w==VK_RETURN){ native++; if(game) old_fullscreen(h); return 0; }
  if(m==WM_KEYDOWN && w==VK_RETURN) enter++;
  if(m==WM_ERASEBKGND) return 1; if(m==WM_SIZE) InvalidateRect(h,0,0);
  if(m==WM_PAINT){ PAINTSTRUCT p; HDC d=BeginPaint(h,&p); RECT r; GetClientRect(h,&r); HBRUSH b=CreateSolidBrush(RGB(200,60,40)); FillRect(d,&r,b); DeleteObject(b);
    b=CreateSolidBrush(RGB(250,220,80)); RECT q={r.right/2-r.bottom/8,r.bottom*3/8,r.right/2+r.bottom/8,r.bottom*5/8}; FillRect(d,&q,b); DeleteObject(b); EndPaint(h,&p); return 0; }
  return DefWindowProcW(h,m,w,l); }
typedef int (__stdcall *F)();
static void run(void){
  char *save, *t=strtok_s(line," \r\n",&save); int a[16]; char *buf[16]={0}; int len[16],n=0;
  if(!strcmp(t,"!stat")){ sprintf(reply,"%d %ld %ld\n",(int)(INT_PTR)win,native,enter); return; }
  char dll[64],fn[64]; strcpy(dll,t); strcpy(fn,strtok_s(0," \r\n",&save));
  while((t=strtok_s(0," \r\n",&save))){ if(*t=='i') a[n]=atoi(t+1); else { int L=strlen(t+1)/2; buf[n]=calloc(1,L+8); len[n]=L; for(int i=0;i<L;i++){ unsigned x; sscanf(t+1+2*i,"%2x",&x); buf[n][i]=x; } a[n]=(int)(INT_PTR)buf[n]; } n++; }
  HMODULE m=LoadLibraryA(dll); void*f=GetProcAddress(m,fn); if(!f){ char g[70]; sprintf(g,"%sA",fn); f=GetProcAddress(m,g);} if(!f){ strcpy(reply,"nofn\n"); return; }
  int r=0; 
  __asm__ volatile("movl %%esp,%%esi\n movl %1,%%ecx\n 1: testl %%ecx,%%ecx\n jz 2f\n pushl -4(%2,%%ecx,4)\n decl %%ecx\n jmp 1b\n 2: call *%3\n movl %%esi,%%esp\n":"=a"(r):"r"(n),"D"(a),"b"(f):"ecx","edx","esi","memory","cc");
  char*o=reply+sprintf(reply,"%d",r); for(int i=0;i<n;i++) if(buf[i]){ o+=sprintf(o," "); for(int j=0;j<len[i];j++) o+=sprintf(o,"%02x",(unsigned char)buf[i][j]); free(buf[i]); } strcpy(o,"\n"); }
DWORD WINAPI net(void*p){ int n; for(;;){ int k=0; char c; while((n=recv(so,&c,1,0))==1&&c!='\n') line[k++]=c; if(n!=1) ExitProcess(0); line[k]=0;
  if(separate) run(); else { SetEvent(want); WaitForSingleObject(done,INFINITE);} send(so,reply,strlen(reply),0);} }
int main(int c,char**v){ WSADATA w; WSAStartup(0x202,&w); separate=atoi(v[2]); int x=atoi(v[3]); game=x>=0;
  WNDCLASSW k={0}; k.lpfnWndProc=proc; k.lpszClassName=x<0?L"OtherApp":L"RGSS Player"; k.hInstance=GetModuleHandleW(0); k.hCursor=LoadCursorW(0,(void*)IDC_ARROW); RegisterClassW(&k);
  RECT r={0,0,640,480}; AdjustWindowRect(&r,0x14CA0000,0); win=CreateWindowExW(0x100,k.lpszClassName,x<0?L"Other":L"Game",0x14CA0000,x<0?50:x,120,r.right-r.left,r.bottom-r.top,0,0,k.hInstance,0); SetForegroundWindow(win); if(c>4) old_fullscreen(win);   // a 4th argument: start in it
  want=CreateEventW(0,0,0,0); done=CreateEventW(0,0,0,0);
  so=socket(AF_INET,SOCK_STREAM,0); struct sockaddr_in a={0}; a.sin_family=AF_INET; a.sin_port=htons(atoi(v[1])); a.sin_addr.s_addr=inet_addr("127.0.0.1"); if(connect(so,(void*)&a,sizeof a)) return 1;
  CreateThread(0,0,net,0,0,0); MSG m;
  for(;;){ DWORD e=MsgWaitForMultipleObjects(1,&want,0,INFINITE,QS_ALLINPUT); if(e==0){ run(); SetEvent(done);} while(PeekMessageW(&m,0,0,0,1)){ TranslateMessage(&m); DispatchMessageW(&m);} } }
