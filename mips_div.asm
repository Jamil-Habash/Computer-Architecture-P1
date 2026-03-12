.data
# No data section needed for this code

.text
.globl main

main:
    addi $zero, $zero, 0      # ADDI R0, R0, 0 (NOP - does nothing, $zero is always 0)

    li   $t1, 17              # ADDI R1, R0, 17 --> $t1 = 17
    li   $t2, 5               # ADDI R2, R0, 5  --> $t2 = 5

    add  $t3, $t1, $zero      # ADD  R3, R1, R0 --> $t3 = $t1

    jal  subroutine           # CLL 4 --> Call subroutine at label 4

    nop                       # unused
    nop                       # unused

    j    loop_start           # J 10 --> Jump forward to label loop_start

after_jump:
    sub  $t4, $t3, $t2        # SUB  R4, R3, R2

    bltz $t4, done            # BLZ  R4, 4 --> If $t4 < 0, branch to done

    addi $t3, $t4, 0          # ADDI R3, R4, 0 --> $t3 = $t4

    addi $zero, $zero, 1      # ADDI R0, R0, 1 --> NOP in MIPS context

loop_start:
    j    after_jump           # J -4 --> Loop back

done:
    jr   $ra                  # JR R14 --> Return from subroutine

# Subroutine labeled as subroutine
subroutine:
    # Dummy subroutine - can add code here if needed
    jr $ra                   # Return immediately
