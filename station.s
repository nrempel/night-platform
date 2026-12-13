.intel_syntax noprefix
.global _start
.section .rodata
plate: .incbin "plate.raw"
angle: .double 0.006135923151542565
amp: .long 1024
.bss
.align 64
prev: .skip 1280*720*4
buf: .skip 1280*720*4
depth: .skip 1280*720*4
sines: .skip 4096
frame: .skip 4
ox: .skip 4
oy: .skip 4
len: .skip 4
rush: .skip 4
rad: .skip 4
centerx: .skip 4
cy: .skip 4
cz: .skip 4
seed: .skip 4
.text
# EAX is a phase in 1024ths of a turn
sine:
 and eax,1023
 mov eax,[sines+rax*4]
 ret
rand:
 imul eax,[seed],1664525
 add eax,1013904223
 mov [seed],eax
 shr eax,8
 ret
_start:
 xor ecx,ecx
table:
 mov [frame],ecx
 fild dword ptr [frame]
 fmul qword ptr [angle]
 fsin
 fimul dword ptr [amp]
 fistp dword ptr [sines+rcx*4]
 inc ecx
 cmp ecx,1024
 jb table
 call audio
 xor ebp,ebp
next:
 mov [frame],ebp
 cmp ebp,197
 jae blackout
 # handheld camera
 imul eax,ebp,5
 call sine
 sar eax,8
 lea eax,[rax+rbp+25]
 mov edx,ebp
 shr edx,1
 sub eax,edx
 mov [ox],eax
 imul eax,ebp,8
 call sine
 sar eax,8
 add eax,36
 mov [oy],eax
 imul esi,eax,1408
 add esi,[ox]
 lea rsi,[plate+rsi*4]
 mov edi,offset buf
 mov edx,720
row:
 mov ecx,640
 rep movsq
 add rsi,512
 dec edx
 jnz row
 cmp ebp,54
 jb weather
 imul eax,ebp,4
 sub eax,204
 cmp ebp,145
 jb setlen
 mov eax,376
 cmp ebp,155
 jb setlen
 mov eax,155
 sub eax,ebp
 imul eax,eax,5
 add eax,376
 cmp ebp,182
 jb setlen
 mov eax,ebp
 sub eax,182
 mov edx,eax
 imul edx,eax
 imul edx,edx,5
 mov [rush],edx
 imul eax,eax,8
 add eax,241
setlen:
 mov [len],eax
 mov edi,offset depth
 xor eax,eax
 mov ecx,460800
 rep stosq
 xor r12d,r12d
 # Sweep spheres along a bending stem in camera space
segment:
 mov r13d,[len]
 sub r13d,r12d
 imul eax,ebp,7
 imul edx,r12d,3
 sub eax,edx
 call sine
 imul eax,r12d
 sar eax,12
 mov edx,r12d
 imul edx,edx,400
 sar edx,10
 add eax,edx
 add eax,256
 sub eax,[oy]
 sub eax,360
 mov r14d,eax
 imul eax,ebp,5
 lea eax,[rax+r12*2]
 call sine
 imul eax,r12d
 sar eax,13
 imul edx,r12d,920
 sar edx,10
 sub eax,edx
 add eax,946
 sub eax,[ox]
 sub eax,640
 mov r15d,eax
 # Foreshortening and final acceleration along optical axis
 mov eax,[rush]
 imul eax,r12d
 xor edx,edx
 div dword ptr [len]
 mov ebx,1024
 sub ebx,eax
 imul r14d,ebx
 imul r15d,ebx
 mov eax,[rush]
 imul eax,r12d
 xor edx,edx
 div dword ptr [len]
 mov ecx,1024
 sub ecx,eax
 imul r15d,ecx
 sar r15d,10
 imul r14d,ecx
 sar r14d,10
 mov ecx,r12d
 shr ecx,1
 sub ebx,ecx
 mov ecx,42
 cmp ebx,ecx
 cmovl ebx,ecx
 mov eax,r14d
 cdq
 idiv ebx
 add eax,360
 mov [cy],eax
 mov eax,r15d
 cdq
 idiv ebx
 add eax,640
 mov [centerx],eax
 mov eax,2048
 sub eax,ebx
 mov [cz],eax
 # Spindle-shaped bud at the free end
 mov eax,17
 mov edx,r12d
 shr edx,5
 sub eax,edx
 cmp r13d,44
 ja stem
 mov eax,r13d
 imul eax,eax,3
 shr eax,2
 inc eax
 cmp r13d,24
 jb stem
 mov eax,44
 sub eax,r13d
 shr eax,1
 add eax,9
stem:
 imul eax,eax,1024
 xor edx,edx
 div ebx
 mov [rad],eax
 mov r8d,eax
 neg r8d
sy:
 mov edi,[cy]
 add edi,r8d
 cmp edi,720
 jae advancey
 imul edi,edi,1280
 add edi,[centerx]
 mov r10d,[rad]
 imul r10d,r10d
 mov eax,r8d
 imul eax,eax
 sub r10d,eax
 mov r9d,[rad]
 neg r9d
sx:
 lea esi,[rdi+r9]
 mov eax,[centerx]
 add eax,r9d
 cmp eax,1280
 jae advancex
 mov eax,r9d
 imul eax,eax
 mov edx,r10d
 sub edx,eax
 jle advancex
 cvtsi2ss xmm0,edx
 sqrtss xmm0,xmm0
 cvtss2si eax,xmm0
 add eax,[cz]
 cmp eax,[depth+rsi*4]
 jle advancex
 mov [depth+rsi*4],eax
 # Warm key from upper left, waxy cuticle glints
 imul eax,r8d,-80
 imul edx,r9d,-52
 add eax,edx
 cdq
 idiv dword ptr [rad]
 add eax,34
 mov ecx,9
 cmp eax,ecx
 cmovl eax,ecx
 mov r11d,eax
 call rand
 and eax,15
 add r11d,eax
 mov eax,r12d
 and eax,7
 cmp eax,1
 ja smooth
 add r11d,11
smooth:
 imul eax,r11d,3
 shr eax,2
 shl eax,16
 imul edx,r11d,76
 and edx,0xff00
 or eax,edx
 mov edx,r11d
 shr edx,2
 or eax,edx
 cmp r11d,135
 jb storepix
 add eax,0x696f78
storepix:
 mov [buf+rsi*4],eax
advancex:
 inc r9d
 cmp r9d,[rad]
 jle sx
advancey:
 inc r8d
 cmp r8d,[rad]
 jle sy
 inc r12d
 cmp r12d,[len]
 jbe segment
weather:
 # Windblown rain at multiple depths, consistent per-drop seeds
 mov dword ptr [seed],9271
 mov ecx,2900
drop:
 call rand
 mov edi,eax
 and edi,31
 add edi,12
 mov esi,eax
 shr esi,5
 imul edx,edi,1
 imul edx,ebp
 add esi,edx
 and esi,1023
 cmp esi,698
 ja skipdrop
 call rand
 mov edx,edi
 shr edx,3
 imul edx,ebp
 sub eax,edx
 and eax,2047
 cmp eax,1280
 jae skipdrop
 cmp eax,6
 jb skipdrop
 imul esi,esi,1280
 add esi,eax
 shr edi,1
 mov eax,edi
 imul eax,eax,0x020202
 movd xmm1,eax
streak:
 movd xmm0,[buf+rsi*4]
 paddusb xmm0,xmm1
 movd [buf+rsi*4],xmm0
 add esi,1280
 test edi,7
 jnz straight
 dec esi
straight:
 dec edi
 jnz streak
skipdrop:
 dec ecx
 jnz drop
 # Exposure pulses and fade in
 mov eax,256
 cmp ebp,12
 jae flash
 imul eax,ebp,21
flash:
 cmp ebp,33
 je bright
 cmp ebp,36
 je bright
 cmp ebp,37
 je bright
 cmp ebp,170
 je bright
 cmp ebp,172
 jne expose
bright:
 mov eax,411
expose:
 cmp eax,256
 je emit
 movd xmm2,eax
 pshuflw xmm2,xmm2,0
 punpcklqdq xmm2,xmm2
 pxor xmm3,xmm3
 mov ecx,1280*720*4
gain:
 sub ecx,16
 movdqa xmm0,[buf+rcx]
 movdqa xmm1,xmm0
 punpcklbw xmm0,xmm3
 punpckhbw xmm1,xmm3
 psllw xmm0,8
 psllw xmm1,8
 pmulhuw xmm0,xmm2
 pmulhuw xmm1,xmm2
 packuswb xmm0,xmm1
 movdqa [buf+rcx],xmm0
 jnz gain
 jmp emit
blackout:
 mov edi,offset buf
 mov ecx,460800
 xor eax,eax
 rep stosq
emit:
 cmp ebp,185
 jb output
 cmp ebp,197
 jae output
 mov ecx,3686400
trail:
 sub ecx,16
 movdqa xmm0,[buf+rcx]
 movdqa xmm1,xmm0
 pavgb xmm1,[prev+rcx]
 pavgb xmm1,xmm0
 movdqa [prev+rcx],xmm0
 cmp ebp,185
 je first
 movdqa [buf+rcx],xmm1
first:
 test ecx,ecx
 jne trail
output:
 mov edi,1
 mov esi,offset buf
 mov edx,3686400
 call write
 inc ebp
 cmp ebp,216
 jb next
 mov eax,60
 xor edi,edi
 syscall
write:
 mov eax,1
 syscall
 test eax,eax
 jle fail
 add rsi,rax
 sub rdx,rax
 jne write
 ret
fail:
 mov eax,60
 mov edi,1
 syscall
.section .rodata
# sample onset, duration, pitch (phase increment), amplitude, noise gain
events:
.long 76000,89000,820,3600,7
.long 92300,55000,1320,2200,5
.long 113000,4000,11500,5400,2
.long 119500,3300,9700,4500,2
.long 129000,5500,13000,4300,1
.long 200000,8200,6400,4200,2
.long 207000,4500,8200,5300,2
.long 218000,4100,14700,3200,1
.long 285000,5400,10800,4700,1
.long 294000,7000,9700,4900,2
.long 301000,4800,13200,3900,2
.long 343000,54000,1010,4100,6
.long 385000,11000,3500,3000,4
.long 393000,36000,1100,11000,10
.long 394000,4100,17500,4800,3
.long -1
.bss
low: .skip 4
mid: .skip 4
.text
audio:
 xor ebp,ebp
 mov dword ptr [seed],71645
sample:
 call rand
 sar eax,8
 sub eax,32768
 mov r8d,eax
 sar r8d,5
 sub eax,[mid]
 sar eax,3
 add [mid],eax
 mov eax,[mid]
 sub eax,[low]
 sar eax,6
 add [low],eax
 mov eax,[mid]
 sar eax,3
 add r8d,eax
 # beating low strings
 imul eax,ebp,1201
 shr eax,10
 call sine
 add r8d,eax
 imul eax,ebp,1220
 shr eax,10
 call sine
 add r8d,eax
 imul eax,ebp,1802
 shr eax,10
 call sine
 sar eax,1
 add r8d,eax
 # Rising gust as the bud accelerates
 mov eax,ebp
 sub eax,366000
 cmp eax,28000
 jae hits
 imul eax,[mid]
 sar eax,15
 add r8d,eax
hits:
 mov edi,offset events
event:
 mov ecx,ebp
 sub ecx,[rdi]
 cmp ecx,[rdi+4]
 jae later
 mov eax,ecx
 imul eax,[rdi+8]
 shr eax,10
 call sine
 imul eax,[rdi+12]
 sar eax,10
 mov esi,[low]
 cmp dword ptr [rdi+4],12000
 ja bass
 mov esi,[mid]
bass:
 imul esi,[rdi+16]
 sar esi,2
 add eax,esi
 mov esi,[rdi+4]
 sub esi,ecx
 movsxd rax,eax
 imul rax,rsi
 cdq
 mov ecx,[rdi+4]
 cqo
 idiv rcx
 add r8d,eax
later:
 add edi,20
 cmp dword ptr [rdi],-1
 jne event
 mov ecx,432000
 sub ecx,ebp
 cmp ecx,ebp
 cmova ecx,ebp
 cmp ecx,16384
 jae full
 imul r8d,ecx
 sar r8d,14
full:
 mov eax,31500
 cmp r8d,eax
 cmovg r8d,eax
 neg eax
 cmp r8d,eax
 cmovl r8d,eax
 mov [buf+rbp*2],r8w
 inc ebp
 cmp ebp,432000
 jb sample
 mov edi,3
 mov esi,offset buf
 mov edx,864000
 jmp write
