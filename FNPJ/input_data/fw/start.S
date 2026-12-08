.section .text.init
.global _start

_start:
    la sp, _stack_top

    /* Copy .data tu ROM sang SRAM */
    la t0, _sidata
    la t1, _sdata
    la t2, _edata
copy_data:
    bgeu t1, t2, clear_bss_init
    lw   t3, 0(t0)
    sw   t3, 0(t1)
    addi t0, t0, 4
    addi t1, t1, 4
    j    copy_data

    /* Xoa vung .bss ve 0 */
clear_bss_init:
    la t0, _sbss
    la t1, _ebss
clear_bss:
    bgeu t0, t1, call_main
    sw   zero, 0(t0)
    addi t0, t0, 4
    j    clear_bss

call_main:
    call main

halt:
    j halt