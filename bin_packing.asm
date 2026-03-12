 # Abdallah Kokash 1220116
 # Jamil Habash 1220194
 ################# Data segment #####################
 .data
 bins: .float 100
 welcomeM: .asciiz "Bin Packing Solver\n\n"
 file_request: .asciiz "please enter file name or path\n"
 errorM: .asciiz "error opening file\n"
 SuccesM: .asciiz "File was opened successfully\n"
 errorF: .asciiz "error in the file format\n"
 fileName: .space 100
 buffer: .space 200
 space:.asciiz " "
 line: .space 100
 output_file_name: .asciiz "output.txt"
 newline: .asciiz "\n"
 menu: .asciiz "\nchoose an option to pack your items:\n1- First Fit(FF).\n2- Best Fit(BF).\n3- Exit(Q/q).\n"
 menuInput: .space 4
 invalidInput: .asciiz "\nInvalid Input\n"
 array: .float 100
 t: .space 10
 tt: .space 10
 ttt: .space 10
 tttt: .space 10
 arrayIndex: .space 60
 bin: .asciiz "Bin"
 colon: .asciiz ":"
 binNumber: .space 12
 FF: .asciiz "First Fit Algorithm:"
 BF: .asciiz "Best Fit Algorithm:"
 ################# Code segment #####################
 .text
 .globl main
  la $a0, welcomeM
  li $v0, 4
  syscall
 main:
  la $s1, buffer
  la $s2, line
  la $s3, array
  li $s4, 0 #array Size
  la $s5, bins
  la $s6, arrayIndex
    
  la $a0, newline
  li $v0, 4
  syscall  
  # Print opening message
  la $a0, file_request
  li $v0, 4
  syscall

  # Read file name or path
  la $a0, fileName
  li $a1, 100
  li $v0, 8
  syscall

  # Remove newline from file name
  la $t1, fileName
 removeNewLine:
  lb $t3, ($t1)
  beqz $t3, endRemoval
  beq $t3, 10, replaceNewLine
  addi $t1, $t1, 1
  j removeNewLine

 replaceNewLine:
  sb $zero, ($t1)

 endRemoval:
  # Open file
  la $a0, fileName
  li $a1, 0
  li $a2, 0
  li $v0, 13
  syscall
  move $s0, $v0
  bltz $v0, file_not_found
  j continue

 file_not_found:
  la $a0, errorM
  li $v0, 4
  syscall
  j main

 continue: 
  # print newline
  la $a0, newline
  li $v0 4
  syscall
  # print success message
  la $a0, SuccesM
  li $v0, 4
  syscall
  # print newline
  la $a0, newline
  li $v0 4
  syscall
  
 read_file:
  move $a0, $s0
  move $a1, $s1
  li $a2, 1
  li $v0, 14
  syscall
  
  blez $v0, closeFile
  # if current byte is a newline, finsih line , if error go to beggining 
  lb $t5, ($s1)
  beq $t5, 10, finish_line
  beq $t5, 13, conRead
  beq $t5, 46, conRead
  blt $t5, 48, invalid_file
  bgt $t5, 57, invalid_file
  # otherwise, append byte to line
  conRead:
  add $t6, $t4, $s2
  sb $t5, ($t6)
  # increment line length
  addi $t4, $t4, 1

  j read_file
    
  finish_line:
  # reset line length
  li $t4, 0
  #check if number is greater than 1 or lower than 0
  li $t1, 94
  li $t2, 0
  move $t3, $s2
  lb $t6, ($t3)
  add $t2, $t2, $t6
  addi $t3, $t3, 1
  lb $t6, ($t3)
  add $t2, $t2, $t6
  bne $t2, $t1, invalid_file
  
  string_to_float:
  move $a1, $s2
  addi $t0, $a1, 2  # Skip '0.'
  li $t1, 0          # Fraction part (integer)
  li $t2, 1          # Divisor (used for decimal placement)

 convert_loop:
  lb $t3, 0($t0)     # Load character from string
  blt $t3, 48, end_conversion
  bgt $t3, 57, end_conversion
  sub $t3, $t3, 48   # Convert ASCII to integer
  mul $t1, $t1, 10   # Shift left (increase place value)
  add $t1, $t1, $t3  # Add new digit
  mul $t2, $t2, 10   # Increase divisor (for decimal placement)
  addi $t0, $t0, 1   # Move to next character
  j convert_loop

 end_conversion:
  mtc1 $t1, $f1      # Move integer fraction to FP register
  mtc1 $t2, $f2      # Move divisor to FP register
  cvt.s.w $f1, $f1   # Convert to single-precision float
  cvt.s.w $f2, $f2   # Convert divisor to single-precision float
  div.s $f0, $f1, $f2 # Perform division
  
  # Insert to array
  mul $t8, $t7, 4
  add $t9, $s3, $t8
  mov.s $f2, $f0
  swc1 $f2, 0($t9)
  addi $t7, $t7, 1
  # Increase array size
  addi $s4, $s4, 1
  j read_file
  
  closeFile:
  # Close file
  move $a0, $s0
  li $v0, 16
  syscall
  
  #open output file
  la $a0, output_file_name
  li $a1, 1
  li $a2, 0
  li $v0, 13
  syscall
  move $s7, $v0
  
  Menu:
  #initailize the bins
  li $t7,0
  loop:
  li $t6, 1
  mtc1 $t6, $f3
  cvt.s.w $f3, $f3
  mul $t8, $t7, 4
  add $t3, $s5, $t8 
  swc1 $f3, 0($t3)
  addi $t7, $t7, 1
  bne $s4, $t7, loop
  # Print Menu
  la $a0, menu
  li $v0 4
  syscall
  
  # Read user choice 
  la $a0, menuInput
  li $a1, 3
  li $v0, 8
  syscall
  
  # Load First and Second byte into t0,t1
  lb $t0, menuInput
  lb $t1, menuInput+1
  
  # Check q or Q to exit program
  li $t2, 'q'
  beq $t0, $t2, continueQ
  li $t2, 'Q'
  beq $t0, $t2, continueQ
  
  # Check if first character is f or F
  li $t2, 'f'
  beq $t0, $t2, continueFF
  li $t2, 'F'
  beq $t0, $t2, continueFF
  
  # Check if first character is b or B
  li $t2, 'b'
  beq $t0, $t2, continueBF
  li $t2, 'B'
  beq $t0, $t2, continueBF
  
  # Else input is invalid
  la $a0, invalidInput
  li $v0, 4
  syscall
  j Menu
  
  # Exit Program
  Exit:
  move $a0, $s7
  li $v0, 16
  syscall
  li $v0, 10
  syscall
  
  # Check if only q or Q enetred
  continueQ:
  li $t2, '\n'
  beq $t1, $t2, Exit
  la $a0, invalidInput
  li $v0, 4
  syscall
  j Menu
  
  # Check if second character is f or F
  continueFF:
  li $t2, 'f'
  beq $t1, $t2, firstFit
  li $t2, 'F'
  beq $t1, $t2, firstFit
  la $a0, invalidInput
  li $v0, 4
  syscall
  j Menu
  
  # Check if second character is b or B
  continueBF:
  li $t2, 'f'
  beq $t1, $t2, bestFit
  li $t2, 'F'
  beq $t1, $t2, bestFit
  la $a0, invalidInput
  li $v0, 4
  syscall
  j Menu
  
  # First Fit Algorithm
  firstFit:
  #here we add the items in each bin 
  li $t0, 1
  li $t8, 10000
  mtc1 $t8,$f6
  mtc1 $t0, $f4
  cvt.s.w $f4, $f4
  cvt.s.w $f6, $f6
  div.s $f8, $f4, $f6
  li $t1, 0
  loop1:
  mul $t2, $t1, 4
  add $t3, $s3, $t2
  lwc1 $f0, 0($t3)
  addi $t1, $t1, 1
  li $t4, 0
  loop2:
  mul $t5, $t4, 4
  add $t6, $s5, $t5
  lwc1 $f1, 0($t6)
  addi $t4, $t4, 1
  c.le.s $f0, $f1
  bc1f loop2 
  sub.s $f2, $f1, $f0
  add.s $f2, $f2, $f8
  swc1 $f2, 0($t6)
  #here we add the index of the bin that each item is in
  add $t9, $s6, $t2
  sw $t4, 0($t9)
  bne $t1, $s4, loop1
  #here we print the result in the input file after checking each index with its item
  li $t0, 1 # T0 is the bin number
  li $t1, 0
  move $a0, $s7
  la $a1, FF
  li $a2, 20
  li $v0, 15
  syscall
  move $a0, $s7
  la $a1, newline
  li $a2, 1
  li $v0, 15
  syscall
  print_bins:
  li $t5, 0
  loop_check:
  mul $t6, $t5, 4
  add $t7, $s6, $t6
  lw $t8, 0($t7)
  addi $t5, $t5, 1
  beq $t0, $t8, finished
  beq $t5, $s4, skip_bin
  bne $t5, $s4, loop_check
  finished:
  move $a0, $s7
  la $a1, bin
  li $a2, 3
  li $v0, 15
  syscall
  jal integer_to_string
  move $a0, $s7
  move $a1, $v0
  li $a2, 1
  li $v0, 15
  syscall
  move $a0, $s7
  la $a1, colon
  li $a2, 1
  li $v0, 15
  syscall
  loopPrint1:
  mul $t2, $t1, 4
  add $t3, $s6, $t2
  lw $t4, 0($t3)
  addi $t1, $t1, 1
  beq $t0, $t4, loopPrint2
  bne $t1, $s4, loopPrint1
  j conti
  loopPrint2:
  add $t5, $s3, $t2
  lwc1 $f12, 0($t5)
  
  jal float_to_string
 
  sb $zero, 0($t9)  
  move $a0, $s7
  move $a1, $s2
  li $a2, 8
  li $v0, 15
  syscall
  move $a0, $s7
  la $a1, space
  li $a2, 1
  li $v0, 15
  syscall
  bne $t1, $s4, loopPrint1
  
  conti:
  move $a0, $s7
  la $a1, newline
  li $a2, 1
  li $v0, 15
  syscall
  skip_bin:
  li $t1, 0
  beq $t0, $s4, return_menu
  addi $t0, $t0, 1
  j print_bins
  return_menu:
  move $a0, $s7
  la $a1, newline
  li $a2, 1
  li $v0, 15
  syscall
  j Menu
  
  # Best Fit Algorithm
  bestFit:
  #here we add the items in each bin 
  li $t1 , 0
  li $t2 , 0
  li $t0, 0
  li $t8, 1000
  mtc1 $t8,$f6
  mtc1 $t0,$f7
  addi $t0, $t0, 1
  mtc1 $t0, $f4
  cvt.s.w $f4, $f4
  cvt.s.w $f7, $f7
  cvt.s.w $f6, $f6
  div.s $f8, $f4, $f6
  loop3:
  mtc1 $t0, $f4
  cvt.s.w $f4, $f4
  mul $t3, $t1, 4
  add $t4, $s3, $t3
  lwc1 $f1, 0($t4)
  addi $t1, $t1, 1
  loop4:
  mul $t5, $t2, 4
  add $t6, $s5, $t5
  lwc1 $f2, 0($t6)
  addi $t2, $t2, 1
  
  sub.s $f3, $f2, $f1
  add.s $f3, $f3, $f8
  c.lt.s $f3, $f7
  bc1t con
  c.le.s $f4, $f3
  bc1t con
  mov.s $f4, $f3
  move $t7, $t2  
  
  con:
  bne $s4, $t2, loop4
  mul $t8, $t7, 4
  subi $t8, $t8, 4
  add $t9, $s5, $t8
  swc1 $f4, 0($t9)
  #here we add the index of the bin that each item is in
  add $t9, $s6, $t3
  sw $t7, 0($t9)
  li $t2 , 0
  bne $s4, $t1, loop3
  #here we print the result in the input file after checking each index with its element 
  li $t0, 1# T0 is the bin number
  li $t1, 0
  move $a0, $s7
  la $a1, BF
  li $a2, 20
  li $v0, 15
  syscall
  move $a0, $s7
  la $a1, newline
  li $a2, 1
  li $v0, 15
  syscall
  print_bins1:
  li $t5, 0
  loop_check1:
  mul $t6, $t5, 4
  add $t7, $s6, $t6
  lw $t8, 0($t7)
  addi $t5, $t5, 1
  beq $t0, $t8, finished1
  beq $t5, $s4, skip_bin1
  bne $t5, $s4, loop_check1
  finished1:
  move $a0, $s7
  la $a1, bin
  li $a2, 3
  li $v0, 15
  syscall
  jal integer_to_string
  move $a0, $s7
  move $a1, $v0
  li $a2, 1
  li $v0, 15
  syscall
  move $a0, $s7
  la $a1, colon
  li $a2, 1
  li $v0, 15
  syscall
  loopPrint3:
  mul $t2, $t1, 4
  add $t3, $s6, $t2
  lw $t4, 0($t3)
  addi $t1, $t1, 1
  beq $t0, $t4, loopPrint4
  bne $t1, $s4, loopPrint3
  j contin
  loopPrint4:
  add $t5, $s3, $t2
  lwc1 $f12, 0($t5)
  
  jal float_to_string
  
  sb $zero, 0($t9)  
  move $a0, $s7
  move $a1, $s2
  li $a2, 8
  li $v0, 15
  syscall
  move $a0, $s7
  la $a1, space
  li $a2, 1
  li $v0, 15
  syscall
  bne $t1, $s4, loopPrint3
  
  contin:
  move $a0, $s7
  la $a1, newline
  li $a2, 1
  li $v0, 15
  syscall
  skip_bin1:
  li $t1, 0
  beq $t0, $s4, return_menu1
  addi $t0, $t0, 1
  j print_bins1
  return_menu1:
  move $a0, $s7
  la $a1, newline
  li $a2, 1
  li $v0, 15
  syscall
  j Menu
  
  invalid_file:
  la $a0, errorF
  li $v0, 4
  syscall
  move $a0, $s0
  li $v0, 16
  syscall
  j Exit
  
  # Convet from float to string
  float_to_string:
  move $t9, $s2 
  li $t5, 48        
  sb $t5, 0($t9)
  li $t6, 46        
  sb $t6, 1($t9)
  addiu $t9, $t9, 2     
  li $t7, 4        
  frac_loop:
  beq $t7, $zero, finish
  li $t6, 10
  mtc1 $t6, $f1
  cvt.s.w $f1, $f1
  mul.s $f12, $f12, $f1
  cvt.w.s $f2, $f12
  mfc1 $t8, $f2
  addiu $t8, $t8, 48 
  sb $t8, 0($t9)
  addiu $t9, $t9, 1
  li $t5, 48
  sub $t8, $t8, $t5
  mtc1 $t8, $f3
  cvt.s.w $f3, $f3
  sub.s $f12, $f12, $f3
  subiu $t7, $t7, 1
  j frac_loop
  finish:
  jr $ra
  
  # Convet from integer to string
  integer_to_string:
  move $a0, $t0
  la $a1, buffer
  li $t6, 10
  addi $v0, $a1, 11
  sb $zero, 0($v0)
  loop_convert:
  divu $a0, $t6
  mflo $a0
  mfhi $t9
  addiu $t9, $t9, 48
  addiu $v0, $v0, -1
  sb $t9, 0($v0)
  bnez $a0, loop_convert
  jr $ra
