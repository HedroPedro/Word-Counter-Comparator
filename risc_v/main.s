#define EXIT_NUM        0x5D
#define MMAP_NUM        222
#define MMAP_SIZE       (4*1024)
#define STDOUT_FILENO   1
#define STDERR_FILENO   2

.section .rodata
hello_str: .asciz "Hello World\n"
.equ hello_size, . - hello_str

.text
.global _start

# a0 - File Descriptor
# a1 - 
print_str:

    jr x1

# a0 - String str
# Returns
# a0 - Amount of Character
# a1 - Amount of Words
start:
    mv t3, a0
    mv a0, x0
    mv a1, x0

    lb t0, 0(t3)

    beq t0, x0, end

    addi t1, t0, -'0'
    li t2, 10
    bltu t1, t2, new_word

    addi t1, t0, -'A'
    li t2, 26
    bltu t1, t2, new_word

    addi t1, t0, -'a'
    li t2, 26
    bltu t1, t2, new_word

    j between_words

new_word:
    addi t3, t3, 1
    
    addi a0, a0, 1
    addi a1, a1, 1
    
    lb t0, 0(t3)
    beq t0, x0, end

    addi t1, t0, -'0'
    li t2, 10
    bltu t1, t2, inside_word

    addi t1, t0, -'A'
    li t2, 26
    bltu t1, t2, -'a'

    j between_words

inside_word:
    addi t5, t5, 1

    addi a0, a0, 1

between_words:
    addi t5, t5, 1

    addi a0, a0, 1

end:
    jr x1

exit:
    li a7, EXIT_NUM 
    mv a0, x0
    ecall

_start:

    jal x1, exit  # jump to target and save position to x1
    