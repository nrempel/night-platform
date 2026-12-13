# MIST / Linux x86-64 / GNU as (AT&T syntax)
# The prototype used GCC 14 with x87 inline assembly. This source retains
# compiler-generated sections and hand-tuned assembly. No C build step.
# RBX / R12 address the two banks of floating point constants below.
# R8D is the frame number, R14D and R15D delimit a worker's output.
# Write packed RGB24 video to fd 1 and mono s16le sound to fd 3.

# Byte displacements into the constant banks
.equ focal_inverse, -32
.equ lantern_offset, -84
.equ lantern_height, -80
.equ column_offset, 12
.equ eaves, 4
.equ roof_height, 8
.equ beam_height, 24
.equ globe_radius, 32
.equ vein_count, 52
.equ petal_plane, 76
.equ throat_depth, 84
.equ normal_step, -96
.equ far_distance, -112
.equ seconds_per_frame, -92
.equ flower_x, -84
.equ flower_y, -80
.equ strike_time, -72
.equ max_reach, -68
.equ water_plane, -64
.equ ripple_strength, -52
.equ hit_threshold, -44
.equ step_scale, -40
.equ fog_distance, -28
.equ flash_time, 24
.equ second_flash, 28
.equ lamp_strength, 76

    .text
    .type rnd, @function

# Congruential noise, mapped to [-1,1) in ST(0).
rnd:
    imull $1664525, seed(%rip), %eax
    flds -24(%rbx)
    addl $1013904223, %eax
    movl %eax, -4(%rsp)
    fimull -4(%rsp)
    movl %eax, seed(%rip)
    ret
    .size rnd, .-rnd
    .type waves, @function

# Four sine octaves for the treeline, veining and mist.
waves:
    flds -92(%rbx)
    fmul %st(1), %st
    fsin
    flds -20(%rbx)
    fmul %st(2), %st
    fsin
    flds -16(%rbx)
    fmul %st(3), %st
    fsin
    fxch %st(3)
    fmuls -12(%rbx)
    fsin
    fxch %st(1)
    fmuls -8(%rbx)
    fxch %st(3)
    fmuls -4(%rbx)
    faddp %st, %st(3)
    fxch %st(2)
    faddp %st, %st(1)
    fxch %st(1)
    fmuls 0(%rbx)
    faddp %st, %st(1)
    ret
    .size waves, .-waves
    .type field, @function

# Sample x,y,z at -32,-24,-20(RBP). Return distance in ST(0).
# mat records which surface won. Stack slots 4 and 8 hold x and y,
# slot 12 starts as z folded to the nearest bay. Slot 24 holds the
# nearest station distance while testing the moving plant.
field:
    sub $56, %rsp
    flds -32(%rbp)
    fstps 4(%rsp)
    flds -24(%rbp)
    fstps 8(%rsp)
    flds -20(%rbp)
    fsts (%rsp)
    fmuls -88(%rbx)
    fistpl 52(%rsp)
    imull $6, 52(%rsp), %eax
    flds (%rsp)
    movl %eax, 12(%rsp)
    fisubl 12(%rsp)
    fsts -12(%rbp)
    fstps 12(%rsp)
# min and max consume two x87 stack entries and leave one.
.macro union
    fcomi %st(1), %st
    fcmovnbe %st(1), %st
    fstp %st(1)
.endm
.macro clip
    fcomi %st(1), %st
    fcmovb %st(1), %st
    fstp %st(1)
.endm
.macro square
    fmul %st, %st
.endm
.macro hypot2
    square
    fxch
    square
    faddp
    fsqrt
.endm
.macro radial offset
    flds 4(%rsp)
    fadds \offset(%rbx)
    flds 12(%rsp)
    hypot2
.endm
    # Brick facade: glazing inset behind a row of stone piers.
    flds 4(%rsp)
    fadds -44(%rbx)
    flds 12(%rsp)
    fabs
    fsubs -28(%rbx)
    fabs
    fsubs -60(%rbx)
    flds 8(%rsp)
    fsubs -60(%rbx)
    fabs
    fsubs 40(%rbx)
    clip
    fsts 36(%rsp)
    fchs
    fldz
    clip
    flds -68(%rbx)
    union
    faddp
    fsts 40(%rsp)

    # Vault and ironwork. The rail axis repeats every six metres.
    flds 4(%rsp)
    fadds eaves(%rbx)
    flds roof_height(%rbx)
    fsubs 8(%rsp)
    clip
    union
    # Support: moulded base, two collars, fluted shaft
    radial column_offset
    fsts 16(%rsp)
    fsubs -100(%rbx)
    flds 4(%rsp)
    fmuls -16(%rbx)
    fsin
    fmuls normal_step(%rbx)
    faddp
    union
    flds 8(%rsp)
    fadds -48(%rbx)
    fabs
    fsubs -108(%rbx)
    flds 16(%rsp)
    fsubs 108(%rbx)
    clip
    union
    flds 8(%rsp)
    fadds -48(%rbx)
    fabs
    fsubs -108(%rbx)
    fabs
    fsubs 72(%rbx)
    flds 16(%rsp)
    fsubs 0(%rbx)
    clip
    union
    # Diagonal truss web underneath each projecting roof beam
    flds 4(%rsp)
    fadds column_offset(%rbx)
    fabs
    fmuls -60(%rbx)
    fadds -56(%rbx)
    fadds -120(%rbx)
    fsubs 8(%rsp)
    fabs
    fsubs 64(%rbx)
    flds beam_height(%rbx)
    fsubs 8(%rsp)
    union
    flds 4(%rsp)
    fadds 20(%rbx)
    clip
    flds 12(%rsp)
    fabs
    fsubs 28(%rbx)
    clip
    union
    # Scalloped fascia along the outer edge of the canopy
    flds 4(%rsp)
    fadds eaves(%rbx)
    fabs
    fsubs 64(%rbx)
    flds 12(%rsp)
    fmuls -52(%rbx)
    fsin
    fmuls 28(%rbx)
    fadds beam_height(%rbx)
    fsubs 8(%rsp)
    clip
    union
    # Pendant cable
    radial lantern_offset
    fsts 20(%rsp)
    fsubs 68(%rbx)
    flds lantern_height(%rbx)
    fsubs 8(%rsp)
    clip
    union
    # Wide conical reflector, rolled lower rim
    flds 8(%rsp)
    fsubs lantern_height(%rbx)
    fsts 28(%rsp)
    fsubs -68(%rbx)
    flds 20(%rsp)
    fmuls -108(%rbx)
    faddp
    fabs
    fsubs 16(%rbx)
    flds 20(%rsp)
    fsubs -48(%rbx)
    clip
    union
    # Circular bead at the lower edge
    flds 20(%rsp)
    fsubs -48(%rbx)
    flds 28(%rsp)
    fsubs 64(%rbx)
    hypot2
    fsubs 16(%rbx)
    union
    # Glass globe
    flds 28(%rsp)
    flds 20(%rsp)
    hypot2
    fsubs globe_radius(%rbx)
    union
    flds 40(%rsp)
    fcomip %st(1), %st
    ja opaque
    flds 36(%rsp)
    fadds 72(%rbx)
    fstps mat(%rip)
    jmp field_done
opaque:
    fldz
    fstps mat(%rip)
field_done:
    fstps 24(%rsp)
    flds 36(%rbx)
    flds 4(%rsp)
    fcomi %st(1), %st
    fstp %st(1)
    jbe .Lwest
    flds (%rsp)
    flds -72(%rbx)
    fcomip %st(1), %st
    jbe .Lfar
    flds X(%rip)
    fsubrp %st, %st(2)
    fxch %st(1)
    fsts 16(%rsp)
    flds Y(%rip)
    flds 8(%rsp)
    fsubp %st, %st(1)
    fstps 20(%rsp)
    flds -124(%rbx)
    fsubrp %st, %st(2)
    flds -108(%rbx)
    fmul %st(2), %st
    fsubrp %st, %st(1)
    fstps 12(%rsp)
    # Polar petal folds. A square term pulls long lobes downward.
    fsts 44(%rsp)
    fld %st
    square
    fmuls 56(%rbx)
    fxch
    fmuls -68(%rbx)
    fsubrs 20(%rsp)
    faddp
    fsts 28(%rsp)
    flds 12(%rsp)
    fpatan
    fstps 40(%rsp)
    flds 12(%rsp)
    flds 28(%rsp)
    hypot2
    fstps 32(%rsp)
    # Back plane of the blossom
    flds (%rsp)
    fsubs -128(%rbx)
    fsts 12(%rsp)
    # Curved stem
    flds 20(%rsp)
    fadds 40(%rbx)
    flds 16(%rsp)
    fsubs 44(%rbx)
    hypot2
    fsubs -64(%rbx)
    fxch
    hypot2
    fsubs 48(%rbx)
    flds Y(%rip)
    fsubs -120(%rbx)
    fsubs 8(%rsp)
    flds X(%rip)
    fadds -60(%rbx)
    fsubs 4(%rsp)
    fxch %st(1)
    fcomi %st(1), %st
    fcmovnbe %st(1), %st
    fstp %st(1)
    fcomi %st(1), %st
    fcmovb %st(1), %st
    fstp %st(1)
    fstps 8(%rsp)
    flds t(%rip)
    flds 44(%rsp)
    flds -56(%rbx)
    fmul %st(1), %st
    fld %st(2)
    fstps 36(%rsp)
    fxch %st(2)
    fmuls -116(%rbx)
    faddp %st, %st(2)
    flds -72(%rbx)
    flds 40(%rsp)
    fmul %st, %st(1)
    fxch %st(3)
    faddp %st, %st(1)
    fsin
    flds -124(%rbx)
    fsubs (%rsp)
    fsts 4(%rsp)
    flds -52(%rbx)
    fmul %st(4), %st
    flds -104(%rbx)
    fmul %st(4), %st
    faddp %st, %st(1)
    fsin
    flds vein_count(%rbx)
    fmul %st(5), %st
    flds -128(%rbx)
    fmulp %st, %st(5)
    faddp %st, %st(4)
    fxch %st(3)
    fsin
    flds -124(%rbx)
    fmulp %st, %st(5)
    fxch %st(4)
    fsin
    flds 56(%rbx)
    fmulp %st, %st(2)
    fxch %st(1)
    fsubrs 60(%rbx)
    fadds 32(%rsp)
    flds -76(%rbx)
    fmul %st(3), %st
    fsubrp %st, %st(1)
    fxch %st(3)
    fmuls 64(%rbx)
    fsubrp %st, %st(3)
    fxch %st(3)
    fmuls 68(%rbx)
    fsubrp %st, %st(2)
    fxch %st(1)
    fabs
    fsubs 72(%rbx)
    flds (%rsp)
    fsubrs petal_plane(%rbx)
    fxch %st(2)
    fmuls -48(%rbx)
    fsubrp %st, %st(2)
    fxch %st(2)
    fmuls 80(%rbx)
    fsubrp %st, %st(1)
    flds 12(%rsp)
    fxch %st(1)
    fcomi %st(1), %st
    fcmovb %st(1), %st
    fstp %st(1)
    fxch %st(1)
    fcomi %st(1), %st
    fcmovb %st(1), %st
    fstp %st(1)
    fstps 12(%rsp)
    flds (%rsp)
    fsubs throat_depth(%rbx)
    flds 32(%rsp)
    hypot2
    fsubs -108(%rbx)
    # Fold a ridged lip around the bell
    flds 32(%rsp)
    fsubs 56(%rbx)
    flds 40(%rsp)
    fmuls -92(%rbx)
    fsin
    fmuls 68(%rbx)
    faddp
    fabs
    fsubs 72(%rbx)
    flds 4(%rsp)
    fsubs -48(%rbx)
    clip
    flds 44(%rsp)
    fsubs -108(%rbx)
    clip
    union
    flds 8(%rsp)
    fxch %st(1)
    fcomi %st(1), %st
    fcmovnbe %st(1), %st
    fstp %st(1)
    flds 12(%rsp)
    fmuls 88(%rbx)
    fxch %st(1)
    fcomi %st(1), %st
    fcmovnbe %st(1), %st
    fstp %st(1)
    fldz
    # Clamp the tendril to the current reach and round its advancing tip.
    flds reach(%rip)
    fcomi %st(1), %st
    fstp %st(1)
    jbe .Lno_whip
    fxch %st(1)
    fstps 32(%rsp)
    flds 4(%rsp)
    fxch %st(1)
    fcomi %st(1), %st
    fxch %st(1)
    fcmovbe %st(1), %st
    fxch %st(1)
    fstps 28(%rsp)
    flds 36(%rsp)
    fld %st(0)
    fadd %st(2), %st
    fadd %st(0), %st
    fsin
    flds 92(%rbx)
    fmul %st(3), %st
    fsin
    flds -124(%rbx)
    fmul %st(4), %st
    fxch %st(3)
    fmuls -44(%rbx)
    faddp %st, %st(3)
    fxch %st(2)
    fsin
    flds 96(%rbx)
    fmul %st(4), %st
    fadds 20(%rsp)
    fxch %st(2)
    fmuls 100(%rbx)
    faddp %st, %st(2)
    fxch %st(1)
    fstps (%rsp)
    flds -108(%rbx)
    fmul %st(3), %st
    fxch %st(3)
    fstps 20(%rsp)
    fxch %st(2)
    fadds 16(%rsp)
    fxch %st(1)
    fmuls 104(%rbx)
    faddp %st, %st(1)
    fxch %st(1)
    fmuls 108(%rbx)
    faddp %st, %st(1)
    flds (%rsp)
    hypot2
    flds 4(%rsp)
    fsubs 20(%rsp)
    hypot2
    flds 28(%rsp)
    fsubs 20(%rsp)
    fmuls 112(%rbx)
    square
    fld1
    faddp
    fdivrs 116(%rbx)
    fsubrs 120(%rbx)
    faddp
    fmuls 124(%rbx)
    flds 32(%rsp)
    fcomi %st(1), %st
    fcmovnbe %st(1), %st
    fstp %st(1)
    jmp .Lplant_test
.Lno_whip:
    fstp %st(0)

# Compare plant and station distances and update the material index.
.Lplant_test:
    flds 24(%rsp)
    fcomip %st(1), %st
    jbe .Lbehind
    fld1
    flds 12(%rsp)
    flds 8(%rsp)
    fcomip %st(1), %st
    fstp %st(0)
    ja .Lplant_material
    fstp %st(0)
    flds -40(%rbx)
.Lplant_material:
    fstps mat(%rip)
    fstps 24(%rsp)
    jmp .Ldistance
.Lwest:
    fstp %st(0)
    jmp .Ldistance
.Lfar:
    fstp %st(0)
    fstp %st(0)
    jmp .Ldistance
.Lbehind:
    fstp %st(0)
.Ldistance:
    flds 24(%rsp)
    addq $56, %rsp
    ret
    .size field, .-field
    .globl _start
    .type _start, @function
_start:
    mov $constants+128, %ebx
    mov $constants+384, %r12d
    # Default: every frame. An optional digit selects a quarter of the film.
    xor %r14d, %r14d
    mov $216, %r15d
    cmpq $1,(%rsp)
    je all_frames
    mov 16(%rsp), %rax
    movzbl (%rax), %r14d
    and $3, %r14d
    imul $54, %r14d, %r14d
    lea 54(%r14), %r15d
all_frames:
    pushq %rbp
    xorl %edx, %edx
    fldz
    movq %rsp, %rbp
    pushq %r10
    subq $64, %rsp

# 432,000 audio samples. Detuned oscillators, rain and filtered rumble.
.Lsynth:
    movl %edx, -20(%rbp)
    xorl %eax, %eax
    fstps -28(%rbp)
    flds -128(%r12)
    fimull -20(%rbp)
    fstps -24(%rbp)
    call rnd
    fld %st(0)
    flds -28(%rbp)
    fsubr %st, %st(1)
    fxch %st(1)
    fmuls -124(%r12)
    faddp %st, %st(1)
    flds -24(%rbp)
    flds -120(%r12)
    fmul %st(1), %st
    fsin
    flds -116(%r12)
    fmul %st(2), %st
    fsin
    fxch %st(2)
    fsubs -112(%r12)
    fmuls -104(%rbx)
    fmul %st(0), %st
    fld1
    faddp %st, %st(1)
    fdivrs -108(%r12)
    fadds -104(%r12)
    fmul %st(3), %st
    fxch %st(2)
    faddp %st, %st(1)
    fmuls -100(%r12)
    fxch %st(3)
    fmuls -96(%r12)
    faddp %st, %st(3)
    faddp %st, %st(2)
    fxch %st(1)
    fistpl -12(%rbp)
    movl -12(%rbp), %eax
	# Smooth the beginning and tail of the soundtrack
    mov $432000, %ecx
    sub %edx, %ecx
    cmp %edx, %ecx
    cmova %edx, %ecx
    cmp $16384, %ecx
    ja full
    imul %ecx, %eax
    sar $14, %eax
full:
    movw %ax, audio(%rdx, %rdx)
    incq %rdx
    cmpq $432000, %rdx
    jne .Lsynth
    fstp %st(0)
    pushq $1
    movl $864000, %edx
    popq %r8
    movl $audio, %esi
    pushq $3
    popq %rdi

# Handle partial writes of the mono soundtrack.
.Lwrite_pcm:
    movl %r8d, %eax
    syscall
    testq %rax, %rax
    jle .Lstart_frames
    subq %rax, %rdx
    addq %rax, %rsi
    testq %rdx, %rdx
    jg .Lwrite_pcm
.Lstart_frames:
    mov %r14d, %r8d
    test %r8d, %r8d
    jz .first
    dec %r8d
.first:
    movl $1280, %r9d

# Frame clock, plant position and reach. Cut to black at frame 207.
.Lframe:
    cmp $207, %r8d
    jb scene
    xor %eax, %eax
    mov $pixels, %edi
    mov $261120, %ecx
    rep stosq
    jmp output
scene:
    mov %r8d,seed(%rip)
    flds seconds_per_frame(%r12)
    movl %r8d, -20(%rbp)
    fimull -20(%rbp)
    fsts t(%rip)
    flds -88(%r12)
    fmul %st(1), %st
    fsin
    fmuls -120(%rbx)
    fadds flower_x(%r12)
    fstps X(%rip)
    flds -44(%rbx)
    fmul %st(1), %st
    fsin
    fmuls -100(%rbx)
    fadds flower_y(%r12)
    fstps Y(%rip)
    flds -40(%rbx)
    fsubr %st(1), %st
    fmuls -76(%r12)
    fldz
    fxch %st(1)
    fcomi %st(1), %st
    fcmovb %st(1), %st
    fxch %st(2)
    fsubs strike_time(%r12)
    flds -128(%rbx)
    fmulp %st, %st(1)
    fcomi %st(1), %st
    fcmovb %st(1), %st
    fstp %st(1)
    faddp %st, %st(1)
    flds max_reach(%r12)
    fxch %st(1)
    fcomi %st(1), %st
    fcmovnbe %st(1), %st
    fstp %st(1)
    xorl %esi, %esi
    xorl %ecx, %ecx
    fstps reach(%rip)

# Flattened raster index in ECX. Jitter the camera ray within its pixel.
.Lpixel:
    flds -36(%rbx)
    fmuls t(%rip)
    xorl %eax, %eax
    movl $-1280, %edi
    fstps -20(%rbp)
    call rnd
    movl %ecx, %eax
    cltd
    fmuls -116(%rbx)
    idivl %r9d
    fadds -20(%rbp)
    xorl %eax, %eax
    subl $552, %edx
    movl %edx, -20(%rbp)
    fiaddl -20(%rbp)
    fmuls focal_inverse(%rbx)
    fstps -40(%rbp)
    call rnd
    movl %ecx, %eax
    cltd
    fmuls -116(%rbx)
    idivl %edi
    addl $320, %eax
    movl %eax, -20(%rbp)
    fiaddl -20(%rbp)
    flds focal_inverse(%rbx)
    fmul %st(1), %st
    fsts -36(%rbp)
    fldz
    fcomip %st(1), %st
    fstp %st(0)
    jbe .Labove_horizon
    fdivrs water_plane(%r12)
    fstps -28(%rbp)
    jmp .Lripple
.Labove_horizon:
    fstp %st(0)
    flds -60(%r12)
    fstps -28(%rbp)

# Distance to the water plane in -28(RBP). Perturb reflected rays.
.Lripple:
    xorl %eax, %eax
    call rnd
    flds -28(%rbp)
    fmuls -56(%r12)
    pushq $115
    pop %rdx
    fsin
    faddp
    movl $0x00000000, -52(%rbp)
    fmuls ripple_strength(%r12)
    fstps -48(%rbp)
    flds -100(%rbx)
    fstps -20(%rbp)
    jmp .Lmarch
.Lmarch_again:
    fstp %st(0)

# March the ray with up to 115 field evaluations. -20(RBP) holds depth.
.Lmarch:
    flds -40(%rbp)
    fmuls -20(%rbp)
    fstps -32(%rbp)
    flds -36(%rbp)
    fmuls -20(%rbp)
    fstps -24(%rbp)
    flds -28(%rbp)
    flds -20(%rbp)
    fcomi %st(1), %st
    jbe .Ldirect
    fsubp %st, %st(1)
    fmuls -48(%rbp)
    fsubs -24(%rbp)
    fsubs -64(%rbx)
    fstps -24(%rbp)
    jmp .Lillumination
.Ldirect:
    fstp %st(0)
    fstp %st(0)

# Evaluate geometry, then accumulate the glow of the nearest light along the ray.
.Lillumination:
    call field
    flds -12(%rbp)
    flds -24(%rbp)
    fsubs lantern_height(%rbx)
    fld %st(0)
    fmulp %st, %st(1)
    flds -32(%rbp)
    fadds lantern_offset(%rbx)
    fmul %st(0), %st
    faddp %st, %st(1)
    fsts -44(%rbp)
    flds -60(%rbx)
    fxch %st(3)
    fcomi %st(3), %st
    fxch %st(3)
    fcmovbe %st(3), %st
    fxch %st(2)
    fmul %st(0), %st
    fadds -48(%r12)
    faddp %st, %st(1)
    flds -20(%rbp)
    fmuls -120(%rbx)
    fld1
    faddp %st, %st(1)
    fmulp %st, %st(1)
    fdivrp %st, %st(1)
    fadds -52(%rbp)
    fstps -52(%rbp)
    flds -20(%rbp)
    fmuls hit_threshold(%r12)
    fcomip %st(1), %st
    ja .Lshade
    flds far_distance(%rbx)
    flds -20(%rbp)
    fcomi %st(1), %st
    fstp %st(1)
    ja .Lfar_plane
    flds step_scale(%r12)
    fmul %st(2), %st
    faddp %st, %st(1)
    fstps -20(%rbp)
    decl %edx
    jne .Lmarch_again
    jmp .Lshade
.Lfar_plane:
    fstp %st(0)
.Lshade:
    # Negative material values are inside recessed window panes.
    # Leave unlit bars at the center and horizontal divisions.
    fstps -60(%rbp)
    flds mat(%rip)
    fstps -56(%rbp)
    flds -56(%rbp)
    fldz
    fcomip %st(1), %st
    fstp %st(0)
    jbe normal
    flds -12(%rbp)
    fabs
    fsubs -28(%rbx)
    fabs
    flds -24(%rbp)
    fsubs -60(%rbx)
    fmuls -92(%rbx)
    fsin
    fabs
    union
    flds -68(%rbx)
    fcomip %st(1), %st
    fstp %st(0)
    ja normal
    flds -24(%rbp)
    fsubs -60(%rbx)
    square
    fmuls -36(%rbx)
    fld1
    faddp
    fdivrs -128(%rbx)
    fld1
    faddp
    fadds -52(%rbp)
    fstps -52(%rbp)

normal:
    # Horizontal courses catch the window light on the station wall.
    flds -32(%rbp)
    fadds column_offset(%rbx)
    ftst
    fnstsw %ax
    sahf
    fstp %st(0)
    ja facade_done
    flds -24(%rbp)
    fmuls -20(%rbx)
    fsin
    fabs
    fmuls 48(%rbx)
    fadds -52(%rbp)
    fstps -52(%rbp)
facade_done:
    # Three offset samples estimate the normal of the visible surface
.macro grad off,op
    mov \off(%rbp), %edi
    flds \off(%rbp)
    \op normal_step(%rbx)
    fstps \off(%rbp)
    call field
    mov %edi,\off(%rbp)
    fsubs -60(%rbp)
.endm
    grad -32,fsubs
    fstps -68(%rbp)
    grad -24,fadds
    fstps -64(%rbp)
    grad -20,fsubs
    flds -64(%rbp)
    fld %st(0)
    fmul %st(1), %st
    flds -68(%rbp)
    fld %st(0)
    fmul %st(1), %st
    faddp %st, %st(2)
    fxch %st(1)
    fadds -36(%r12)
    fld %st(3)
    fmul %st(4), %st
    faddp %st, %st(1)
    fsqrt
    fxch %st(1)
    faddp %st, %st(2)
    flds -32(%r12)
    fmul %st, %st(3)
    fxch %st(2)
    faddp %st, %st(3)
    fdivrp %st, %st(2)
    flds -20(%rbp)
    fadds fog_distance(%r12)
    fdivrs -20(%rbp)
    fstps -60(%rbp)
    fldz
    fxch %st(2)
    fcomi %st(2), %st
    fld %st(2)
    fcmovnb %st(1), %st
    fmulp %st, %st(2)
    fxch %st(1)
    fadds 108(%rbx)
    fstps -48(%rbp)
    flds -56(%rbp)
    fcomip %st(2), %st
    fstp %st(1)
    jbe .Lspecular
    flds -20(%rbp)
    fsubrs -24(%r12)
    fmuls -20(%r12)
    flds -68(%rbx)
    fxch %st(1)
    fcomi %st(1), %st
    fcmovb %st(1), %st
    fstp %st(1)
    fld1
    fxch %st(1)
    fcomi %st(1), %st
    fcmovnbe %st(1), %st
    fstp %st(1)
    fmuls -48(%rbp)
    fstps -48(%rbp)

# Wet highlight, surface texture and distant fog.
.Lspecular:
    fsubs -28(%rbx)
    fmuls -36(%rbx)
    fmul %st(0), %st
    fld1
    faddp %st, %st(1)
    fstps -64(%rbp)
    flds -20(%rbp)
    fmuls -16(%r12)
    fsin
    flds -32(%rbp)
    fmuls -104(%rbx)
    flds -24(%rbp)
    fmuls -92(%rbx)
    faddp %st, %st(1)
    faddp %st, %st(1)
    call waves
    fstps -68(%rbp)
    flds -128(%rbx)
    fmuls -36(%rbp)
    fsin
    fmuls -12(%r12)
    fadds -40(%rbp)
    call waves
    fstps -24(%rbp)
    flds -36(%rbp)
    fabs
    flds -8(%r12)
    fmul %st(1), %st
    fsubrs -4(%r12)
    flds -24(%rbp)
    fmuls 0(%r12)
    faddp %st, %st(1)
    fstps -24(%rbp)
    flds -28(%rbp)
    flds far_distance(%rbx)
    fcomip %st(1), %st
    fstp %st(0)
    jbe .Ltreeline
    fstp %st(0)
    flds -36(%rbp)
    fadds 4(%r12)
    fabs
.Ltreeline:
    fstps -72(%rbp)
    flds -128(%rbx)
    fmuls -40(%rbp)
    xorl %eax, %eax
    call waves
    fmuls 8(%r12)
    call rnd
    fmuls 12(%r12)
    faddp %st, %st(1)
    fadds 16(%r12)
    flds -72(%rbp)
    fxch %st(1)
    fcomip %st(1), %st
    fstp %st(0)
    jbe .Llightning
    flds -24(%rbp)
    fmuls 20(%r12)
    fstps -24(%rbp)
.Llightning:
    xorl %eax, %eax
    call rnd
    xorl %eax, %eax
    flds t(%rip)
    flds flash_time(%r12)
    fsubr %st(1), %st
    fmuls -52(%rbx)
    fxch %st(1)
    fsubs second_flash(%r12)
    fmuls 32(%r12)
    fxch %st(1)
    fmul %st(0), %st
    fld1
    fadd %st, %st(1)
    fxch %st(1)
    fdivrs -56(%rbx)
    fxch %st(2)
    fmul %st(0), %st
    fadd %st(1), %st
    fdivr %st(1), %st
    faddp %st, %st(2)
    fadd %st, %st(1)
    fxch %st(1)
    fstps -72(%rbp)
    flds -68(%rbp)
    fmuls -48(%rbx)
    faddp %st, %st(1)
    fmuls -48(%rbp)
    fstps -48(%rbp)
    flds -64(%rbp)
    fdivrs 36(%r12)
    fstps -32(%rbp)
    flds -60(%rbp)
    fmul %st(0), %st
    fstps -64(%rbp)
    flds -40(%rbp)
    fmuls -28(%rbp)
    flds 40(%r12)
    fsubr %st(1), %st
    fabs
    flds 44(%r12)
    fsubr %st, %st(1)
    fxch %st(1)
    fabs
    fstps -40(%rbp)
    flds -120(%rbx)
    fmul %st(3), %st
    faddp %st, %st(1)
    fstps -36(%rbp)
    flds 48(%r12)
    fmulp %st, %st(2)
    fld1
    fsubs -60(%rbp)
    fstps -60(%rbp)

# Tone and clamp one channel at a time, R then G then B.
.Lchannel:
    flds -56(%rbp)
    movl %eax, %edx
    fld1
    fcomip %st(1), %st
    jne .Lstation_color
    flds 52(%r12)
    testq %rax, %rax
    fcmove %st(1), %st
    fstp %st(1)
    jmp .Lsurface
.Lstation_color:
    fstp %st(0)
    flds 56(%r12)
.Lsurface:
    movl %edx, -68(%rbp)
    fildl -68(%rbp)
    flds 60(%r12)
    fmul %st(1), %st
    fadds 64(%r12)
    flds -24(%rbp)
    fmul %st(1), %st
    flds far_distance(%rbx)
    flds -20(%rbp)
    fcomip %st(1), %st
    fstp %st(0)
    ja .Lsky
    fstp %st(0)
    fxch %st(2)
    fmuls -48(%rbp)
    fadds -32(%rbp)
    fmuls -60(%rbp)
    fxch %st(2)
    fmuls -64(%rbp)
    faddp %st, %st(2)
    fxch %st(1)
    jmp .Llamp
.Lsky:
    fstp %st(3)
    fstp %st(0)
    fxch %st(1)
.Llamp:
    flds -44(%rbp)
    flds 68(%r12)
    fcomip %st(1), %st
    fstp %st(0)
    fld1
    fcmovbe %st(1), %st
    fstp %st(1)
    fmuls -72(%rbp)
    flds 72(%r12)
    fmulp %st, %st(2)
    fxch %st(1)
    fsubrs lamp_strength(%r12)
    fmuls -52(%rbp)
    faddp %st, %st(1)
    flds -28(%rbp)
    flds -20(%rbp)
    fcomip %st(1), %st
    fstp %st(0)
    jbe .Lclamp
    fmuls -36(%rbp)
    flds -40(%rbp)
    flds 80(%r12)
    fcomip %st(1), %st
    fstp %st(0)
    jbe .Ltrack_test
    fadds 84(%r12)
    jmp .Lsleepers
.Ltrack_test:
    flds 88(%r12)
    fxch %st(2)
    fcomi %st(2), %st
    fstp %st(2)
    jbe .Lclamp
    flds -28(%rbx)
    fcomip %st(2), %st
    jbe .Lclamp
.Lsleepers:
    flds -28(%rbp)
    fmuls 92(%r12)
    fsin
    fmuls 96(%r12)
    fadds -116(%rbx)
    fmulp %st, %st(1)
.Lclamp:
    fadd %st(2), %st
    fldz
    fxch %st(1)
    fcomi %st(1), %st
    fcmovb %st(1), %st
    fstp %st(1)
    fld1
    fxch %st(1)
    fcomi %st(1), %st
    fcmovnbe %st(1), %st
    fstp %st(1)
    fmuls 100(%r12)
    fistpl -12(%rbp)
    movl -12(%rbp), %edx
    movb %dl, pixels(%rsi, %rax)
    incq %rax
    cmpq $3, %rax
    jne .Lchannel
    fstp %st(0)
    fstp %st(0)
    incl %ecx
    addq $3, %rsi
    cmpl $696320, %ecx
    jne .Lpixel
    # Wind-driven streaks, blend with saturation
    mov $1900, %ecx
    mov $0x00161616, %eax
    movd %eax, %xmm1
rain:
    call rnd
    fstp %st(0)
    mov seed(%rip), %eax
    shr $11, %eax
    cmp $2020000, %eax
    ja next_drop
    xor %edx, %edx
    push $3
    pop %rdi
    div %edi
    lea pixels+15(%rax, %rax,2), %eax
    mov $14, %edi
fall:
    movd (%rax), %xmm0
    paddusb %xmm1, %xmm0
    movd %xmm0,(%rax)
    add $3840, %eax
    test $3, %edi
    jne wind
    sub $3, %eax
wind:
    dec %edi
    jnz fall
next_drop:
    loop rain
    # Two consecutive frames with 3:1 weights
    mov $2088960, %ecx
blur:
    sub $16, %ecx
    movdqa pixels(%rcx), %xmm0
    movdqa history(%rcx), %xmm1
    movdqa %xmm0,history(%rcx)
    pavgb %xmm0, %xmm1
    pavgb %xmm0, %xmm1
    movdqa %xmm1,pixels(%rcx)
    jnz blur
    cmp %r14d, %r8d
    jb skip
output:
    pushq $1
    movl $2088960, %edx
    popq %r10
    movl $pixels, %esi
    pushq $1
    popq %rdi

# Write 2,088,960 RGB bytes. Retry short writes.
.Lwrite_rgb:
    movl %r10d, %eax
    syscall
    testq %rax, %rax
    jle .Lnext_frame
    subq %rax, %rdx
    addq %rax, %rsi
    testq %rdx, %rdx
    jg .Lwrite_rgb
skip:
.Lnext_frame:
    incl %r8d
    cmp %r15d, %r8d
    jne .Lframe
    pushq $60
    xorl %edi, %edi
    popq %rax
    syscall
    .size _start, .-_start
    .local audio
    .comm audio,864000,32
    .local pixels
    .comm pixels,2088960,32
    .local Y
    .comm Y,4,4
    .local X
    .comm X,4,4
    .local reach
    .comm reach,4,4
    .local mat
    .comm mat,4,4
    .local t
    .comm t,4,4
    .local seed
    .comm seed,4,4
.section .rodata
constants:
# Common values are grouped so one signed byte can address each float.
# Reassemble after changing a value. Several shapes share constants.
.LC29:   .float 5  # -128(%rbx)
.LC26:   .float 4  # -124(%rbx)
.LC34:   .float 0.100000001  # -120(%rbx)
.LC37:   .float 0.5  # -116(%rbx)
.LC88:   .float 50  # far_distance(%rbx)
.LC27:   .float 0.400000006  # -108(%rbx)
.LC39:   .float 6  # -104(%rbx)
.LC62:   .float 0.0599999987  # -100(%rbx)
.LC90:   .float 0.00400000019  # normal_step(%rbx)
.LC2:    .float 11  # -92(%rbx)
.LC11:   .float 0.166666672  # -88(%rbx)
.LC12:   .float 1.94  # lantern_offset(%rbx)
.LC16:   .float 1.57  # lantern_height(%rbx)
.LC21:   .float 0.065  # -76(%rbx)
.LC25:   .float 7  # -72(%rbx)
.LC28:   .float 0.119999997  # -68(%rbx)
.LC32:   .float 1.29999995  # -64(%rbx)
.LC35:   .float 0.600000024  # -60(%rbx)
.LC36:   .float 1.39999998  # -56(%rbx)
.LC38:   .float 24  # -52(%rbx)
.LC47:   .float 0.22  # -48(%rbx)
.LC52:   .float 3  # -44(%rbx)
.LC10:   .float 2  # -40(%rbx)
.LC81:   .float 14  # -36(%rbx)
.LC82:   .float 0.00117647054  # focal_inverse(%rbx)
.LC96:   .float 1.10000002  # -28(%rbx)
.LC0:    .float 4.65661287e-10  # -24(%rbx)
.LC3:    .float 31  # -20(%rbx)
.LC4:    .float 127  # -16(%rbx)
.LC5:    .float 441  # -12(%rbx)
.LC6:    .float 0.419999987  # -8(%rbx)
.LC7:    .float 0.159999996  # -4(%rbx)
.LC8:    .float 0.0799999982  # +0(%rbx)
.LC13:   .float 1.08  # +eaves(%rbx)
.LC14:   .float 2.28  # +roof_height(%rbx)
.LC15:   .float 2.67  # +column_offset(%rbx)
.LC17:   .float 0.0160000008  # +16(%rbx)
.LC18:   .float 1.02  # +20(%rbx)
.LC19:   .float 2.15  # +beam_height(%rbx)
.LC20:   .float 0.0480000004  # +28(%rbx)
.LC22:   .float 0.108  # +globe_radius(%rbx)
.LC24:   .float -0.180000007  # +36(%rbx)
.LC30:   .float 0.660000026  # +40(%rbx)
.LC31:   .float 1.03999996  # +44(%rbx)
.LC33:   .float 0.125  # +48(%rbx)
.LC40:   .float 81  # +vein_count(%rbx)
.LC41:   .float 0.31  # +56(%rbx)
.LC42:   .float -0.585  # +60(%rbx)
.LC43:   .float 0.027  # +64(%rbx)
.LC44:   .float 0.00899999961  # +68(%rbx)
.LC45:   .float 0.0219999999  # +72(%rbx)
.LC46:   .float 3.68  # +petal_plane(%rbx)
.LC48:   .float 0.08  # +80(%rbx)
.LC49:   .float 4.8499999  # +throat_depth(%rbx)
.LC50:   .float 0.389999986  # +88(%rbx)
.LC51:   .float 0.850000024  # +92(%rbx)
.LC53:   .float 0.104999997  # +96(%rbx)
.LC54:   .float 0.189999998  # +100(%rbx)
.LC55:   .float 0.379999995  # +104(%rbx)
.LC56:   .float 0.0900000036  # +108(%rbx)
.LC57:   .float 13  # +112(%rbx)
.LC58:   .float 0.0350000001  # +116(%rbx)
.LC59:   .float -0.0450000018  # +120(%rbx)
.LC60:   .float 0.469999999  # +124(%rbx)
.LC65:   .float 2.08333331e-05  # -128(%r12)
.LC66:   .float 0.00499999989  # -124(%r12)
.LC67:   .float 330  # -120(%r12)
.LC68:   .float 340  # -116(%r12)
.LC69:   .float 8  # -112(%r12)
.LC70:   .float 120000  # -108(%r12)
.LC71:   .float 35000  # -104(%r12)
.LC72:   .float 2000  # -100(%r12)
.LC73:   .float 1500  # -96(%r12)
.LC74:   .float 0.0416666679  # seconds_per_frame(%r12)
.LC75:   .float 1.5  # -88(%r12)
.LC76:   .float 1.4  # flower_x(%r12)
.LC77:   .float 0.34  # flower_y(%r12)
.LC78:   .float 0.409999996  # -76(%r12)
.LC79:   .float 7.75  # strike_time(%r12)
.LC80:   .float 3.95000005  # max_reach(%r12)
.LC83:   .float -552.5  # water_plane(%r12)
.LC61:   .float 1000  # -60(%r12)
.LC84:   .float 122  # -56(%r12)
.LC85:   .float 0.012  # ripple_strength(%r12)
.LC86:   .float 0.00700000022  # -48(%r12)
.LC87:   .float 0.000850000011  # hit_threshold(%r12)
.LC89:   .float 0.920000017  # step_scale(%r12)
.LC91:   .float 9.99999994e-09  # -36(%r12)
.LC92:   .float 0.349999994  # -32(%r12)
.LC93:   .float 17  # fog_distance(%r12)
.LC94:   .float 4.69999981  # -24(%r12)
.LC95:   .float 1.20000005  # -20(%r12)
.LC97:   .float 18  # -16(%r12)
.LC98:   .float 0.300000012  # -12(%r12)
.LC99:   .float 1.70000005  # -8(%r12)
.LC100:  .float 0.899999976  # -4(%r12)
.LC101:  .float 0.0450000018  # +0(%r12)
.LC102:  .float 0.0259999987  # +4(%r12)
.LC103:  .float 0.0260000005  # +8(%r12)
.LC104:  .float 0.0140000004  # +12(%r12)
.LC105:  .float 0.0399999991  # +16(%r12)
.LC106:  .float 0.73  # +20(%r12)
.LC107:  .float 1.60000002  # +flash_time(%r12)
.LC108:  .float 7.5  # +second_flash(%r12)
.LC109:  .float 20  # +32(%r12)
.LC110:  .float 0.34  # +36(%r12)
.LC111:  .float 0.430000007  # +40(%r12)
.LC112:  .float 0.519999981  # +44(%r12)
.LC113:  .float 0.0120000001  # +48(%r12)
.LC63:   .float 0.29  # +52(%r12)
.LC64:   .float 0.289999992  # +56(%r12)
.LC114:  .float 0.129999995  # +60(%r12)
.LC115:  .float 0.439999998  # +64(%r12)
.LC116:  .float 0.014  # +68(%r12)
.LC117:  .float 0.06  # +72(%r12)
.LC118:  .float 0.147  # +lamp_strength(%r12)
.LC119:  .float 0.0320000015  # +80(%r12)
.LC120:  .float 0.24  # +84(%r12)
.LC121:  .float -0.200000003  # +88(%r12)
.LC122:  .float 12  # +92(%r12)
.LC123:  .float 0.170000002  # +96(%r12)
.LC124:  .float 255  # +100(%r12)

.local history
.comm history,2088960,16
