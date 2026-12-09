
.syntax unified
.cpu cortex-m4
.fpu fpv4-sp-d16
.thumb

.global stack
.global reset_handler
.global main

.section .vector_table,"a",%progbits
.word stack
.word reset_handler + 1

.section .text.reset_handler
reset_handler:

    /* Enable Cortex-M4 FPU */
    ldr r0, =0xE000ED88
    ldr r1, [r0]
    ldr r2, =0x00F00000
    orrs r1, r1, r2
    str r1, [r0]

    dsb
    isb

    /* Copy initialized variables from FLASH to RAM */
    ldr r0, =_sidata
    ldr r1, =_sdata
    ldr r2, =_edata

data_copy:
    cmp r1, r2
    bge bss_init

    ldr r3, [r0]
    str r3, [r1]

    adds r0, #4
    adds r1, #4
    b data_copy

    /* Zero-initialize .bss */
bss_init:
    ldr r1, =_sbss
    ldr r2, =_ebss
    movs r3, #0

bss_clear:
    cmp r1, r2
    bge startup_done

    str r3, [r1]
    adds r1, #4
    b bss_clear

startup_done:
    bl main

1:
    b 1b
