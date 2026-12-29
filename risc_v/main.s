.set EXIT_NUM,        0x5D

.set WRITE_NUM,       0x40
.set STDOUT_FILENO,   1
.set STDERR_FILENO,   2

.set MMAP_NUM,        222
.set MMAP_SIZE,       (4*1024)
.set PROT_READ,       0x1
.set MAP_SHARED,      0x1
.set MUNMAP_NUM,      215

.set OPENAT_NUM,      56
.set AT_FDCWD,        -100
.set O_RDONLY,        0

.set CLOSE_NUM,       57

.section .rodata
hello_str: .asciz "Hello World\n"
no_args_str: .asciz "Try ./main <file>\n"
file_str: .asciz "File: "
not_found_str: .asciz " not found\n"
amount_chars_str: .asciz "Amount of characters: "
amount_words_str: .asciz "Amount of words: "

.text
.global _start

print_newline:
    li a7, WRITE_NUM
    li a0, STDOUT_FILENO
    addi a1, sp, -4
    li t0, 0xA
    sb t0, 0(a1)
    li a2, 1
    ecall
    jr ra
    

# a0 - File Descriptor
# a1 - Number
# This uses the M extension, the M extension should not affect the automaton logic
print_uint:
    mv t0, a1
    li t1, 10
    addi sp, sp, -16
    sw ra, 12(sp)

    addi a1, sp, 11
    sb zero, 11(sp)

    .uint_loop:
        addi a1, a1, -1
        remu t2, t0, t1
        divu t0, t0, t1

        addi t2, t2, '0'
        sb t2, 0(a1) 
        bne t0, zero, .uint_loop

    jal ra, print_str

    lw ra, 12(sp)
    addi sp, sp, 16
    jr ra

# a0 - File Descriptor
# a1 - String (zero terminated)
print_str:
    addi a7, zero, WRITE_NUM
    mv a2, zero
    mv t0, a1

    .str_loop:
        lbu t1, 0(t0)
        beq t1, zero, .exit
        addi a2, a2, 1
        addi t0, t0, 1
        j .str_loop
    .exit:
    ecall
    jr ra

# a0 - String str
# Returns
# a0 - Amount of Character
# a1 - Amount of Words
automaton:
    mv t3, a0
    mv a0, zero
    mv a1, zero

    lbu t0, 0(t3)
    beq t0, zero, end

    addi t1, t0, -'0'
    li t2, 10
    bltu t1, t2, new_word

    addi t1, t0, -'A'
    li t2, 26
    bltu t1, t2, new_word

    addi t1, t0, -'a'
    bltu t1, t2, new_word

    j between_words

new_word:
    addi t3, t3, 1
    
    addi a0, a0, 1
    addi a1, a1, 1
    
    lbu t0, 0(t3)
    beq t0, zero, end

    addi t1, t0, -'0'
    li t2, 10
    bltu t1, t2, inside_word

    addi t1, t0, -'A'
    li t2, 26
    bltu t1, t2, inside_word

    addi t1, t0, -'a'
    bltu t1, t2, inside_word

    j between_words

inside_word:
    addi t3, t3, 1

    addi a0, a0, 1

    lbu t0, 0(t3)
    beq t0, zero, end
    
    addi t1, t0, -'0'
    li t2, 10
    bltu t1, t2, inside_word

    addi t1, t0, -'A'
    li t2, 26
    bltu t1, t2, inside_word

    addi t1, t0, -'a'
    bltu t1, t2, inside_word
    # Fall to between words because is not a alphanumeric value

between_words:
    addi t3, t3, 1

    addi a0, a0, 1

    lbu t0, 0(t3)
    beq t0, zero, end
    
    addi t1, t0, -'0'
    li t2, 10
    bltu t1, t2, new_word

    addi t1, t0, -'A'
    li t2, 26
    bltu t1, t2, new_word

    addi t1, t0, -'a'
    bltu t1, t2, new_word

    j between_words

end:
    jr ra

# a0 - code
exit:
    li a7, EXIT_NUM
    ecall

_start:
    lw t0, 0(sp)
    addi t0, t0, -1
    li t1, 1
    bge t0, t1, .skip_no_args
    li a0, STDERR_FILENO
    la a1, no_args_str
    jal print_str

    not a0, zero
    j exit

    .skip_no_args:
    addi sp, sp, 8

    li a0, AT_FDCWD
    lw a1, 0(sp) # Get first argument
    li a2, O_RDONLY
    li a7, OPENAT_NUM
    mv s1, a1 # save before calling
    ecall

    bgez a0, .file_found

    li a0, STDERR_FILENO
    la a1, file_str
    jal print_str

    li a0, STDERR_FILENO
    mv a1, s1
    jal print_str

    li a0, STDERR_FILENO
    la a1, not_found_str
    jal print_str

    not a0, zero
    j exit

    .file_found:
    mv s1, a0 # Keep it to later
    mv a4, a0
    li a7, MMAP_NUM
    addi a0, zero, 0
    li a1, MMAP_SIZE
    li a2, PROT_READ
    li a3, MAP_SHARED
    addi a5, zero, 0
    ecall

    mv s2, a0
    jal automaton 

    mv s3, a0
    mv s4, a1

    li a0, STDOUT_FILENO
    la a1, amount_chars_str
    jal print_str

    li a0, STDOUT_FILENO
    mv a1, s3
    jal print_uint
    jal print_newline

    li a0, STDOUT_FILENO
    la a1, amount_words_str
    jal print_str

    li a0, STDOUT_FILENO
    mv a1, s4
    jal print_uint
    jal print_newline

    .close_mmap:
    li a7, MUNMAP_NUM
    mv a0, s2
    li a1, MMAP_SIZE
    ecall

    .close_fp:
    li a7, CLOSE_NUM
    mv a0, s1
    ecall

    mv a0, zero
    j exit
