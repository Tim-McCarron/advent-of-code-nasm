; https://adventofcode.com/2025/day/1

; welcome to tims epic x86_64 NETWIDE assembler program and instructional
; tim is currently employed at work and is a computer guy and noted asm man.
; today he is doing the advent of code day 1 part 1

; the best way to actual learn assembly is not reading this. It's playing 100+ hours of stationeers.

; sections are like telling the computer which part of your program is the bread, peanut butter, and raspberry jam on the sandwich
section .data
    strMsg db "Final answer: ", 0
    strMsgLen equ $ - strMsg
    ; These are stored as preallocated chunks of data in case we want to print them to the terminal.
    ; For whatever reason the syscall for "write" requires an actual memory address not just a register value.
    L db 'L', 1
    R db "R", 1
    ; also FYI "db" is for "define byte" so a single ascii char will fit into each if i add da numba 1 after.
    ; wow! lots of memory for a guy like me!
    fileName db "input.txt", 0

; pretty sure bss stands for business stuff slaps (we love business) 
section .bss
    ; I think .bss can be used like .data but this stuff is for unintialized garbo bytes that ill change later.
    ; input text file is actually 18176 bytes long. Bumped it to 20k for READABILITy(?) roundness? idk.
    ; anyways this is a big ol hunk of HEAP space we can read in the input file from and slap it into.
    ; remember dear friends, linus HATES when you do a ton of tiny syscalls. Let's do a single one for read!
    inputBuf resb 20000
    ; 4 bytes for writing the file descriptor (input.txt description? "handsome")
    fileDesc resq 1
    ; this stores result of fstat syscall return struct
    statbuf resb 144
    ; small buffer to hold our reslut number as ascii
    resultBuf resb 12

; text section are the actual instructions. globo is saying "he computer, start on THIS label (_start)"
section .text
    global _start

printMessage:
    ; (Below is printing stuff / comments because i'll forget later and it's useful to write down)
    ; syscall shit for write. Syscalls require you to set up some pre defined registers that define what the system is supposed to even do. https://x64.syscall.sh/
    ; rax = 1 for the syscall number. Different for different operating systems btw. This is the linux syscall since Im running this inside a ubuntu container.
    ; mac syscalls are weird as hell if you are writing arm or using a translation layer for the x86 instructions. I think they sort of expect you to link a c
    ; library and call them that way. You can technically still write the numbers in directly but they are bigly weird hex things that are more confusing.
    mov rax, 1
    ; rdi = 1 for file descriptor stdout. the os gets nervous when it has to write somewhere without knowing who or what it is. we must make the os happy :)
    ; we're writing this to the program "out" instead of to a file. In this case it's the terminal i ran the program from.
    mov rdi, 1
    ; rsi = the memory location of the first part of the thing we want to print
    mov rsi, strMsg
    ; rdx = the length of the thing to print. Mismatch these things at your peril. (It normally just fails and doesn't print anything.
    ; Have fun trying to pull the error out of another register to print it lmao)
    mov rdx, strMsgLen
    ; ok now that we've set all the stuff we can finally fire our musket. I will not explain the print stuff again. If it doesn't make sense now
    ; it's all over for you pal... bad news.
    syscall
    ret

_start:
    ; ok enough of this... let's read in our challenge input!

    ; syscall for opening da file!
    mov rax, 2
    ; rdi = our fileName pointer! Why dont we need to specify the length here? fun fact time: (tl;dr write calls can have arbitrary data while open requires a string)
    ; https://stackoverflow.com/questions/55262374/why-does-the-linux-open-system-call-not-need-a-buffer-size-parameter-for-the-pat
    mov rdi, fileName
    ; rsi = flags for stuff i dont care about. zero that bad boy out using a FANCY little piece of tech
    xor rsi, rsi
    ; once we call da system here it will place the file handler into rax. We can read it from there (unless it's botched. There is no error handling where we're headed!)
    syscall
    ; keep track of file descriptor here before clearing rax.
    ; the brackets around fileDesc are like "put the value of rax into the location of fileDesc"
    mov [fileDesc], rax

    ; let's also run the fstat syscall to grab the file size as well
    mov rax, 5
    mov rdi, [fileDesc]
    ; setting rsi to our preallocated memory location to plop the fstat value there
    mov rsi, statbuf
    syscall
    ; this is a bit confusing, but "stat" or "fstat" basically retreives a bunch of information about
    ; a given file. If you check the definition online you'll see a ton of c examples that show it as 
    ; a struct with a bunch of properties. Because we are not using that fancy newfangled "c" language
    ; we need to just load the 8 byte value of the "st_size" struct property by adding an offset of 48
    ; to the statbuf memory location.
    mov r13, [statbuf + 48]

    ; syscall for read is 0
    xor rax, rax
    ; file descriptor is stored in mem
    mov rdi, [fileDesc]
    ; our prefined buffer location in our big beautiful heap of memory
    mov rsi, inputBuf
    ; normally you'd care about this number of bytes (to read in) but im literally filled to the brim with memory.
    mov rdx, 20000
    syscall


    ; Set r8 register to the initial value of the "dial"
    ; ill use a full size register for adding/subtracting the current dial position
    mov r8, 50
    ; set r9 to zero and use it as a counter for the number of times the dial hit 0
    mov r9, 0

    ; for checking the actual letter/individual number i need to load in a single byte via a byte register
    ; that way i can compare the literal ascii character or subtract it into a real integer and do math on it
    ; the "rel" keyword here is to explicitly tell the program to use RIP relative addressing instead of
    ; absolute addressing. Yea that's what it's actually called. morbid!
    lea rsi, [rel inputBuf]
    ; keep in mind rsi now contains the address of our data not the literal value.

    ; a note on "call" vs "jump":
    ; both of them will send the program to a new label and start executing from there.
    ; Call will actually push the next instructions memory location onto the stack before jumping
    ; then you can use "ret" to pop that location off and read it/automatically return to (pretty handy!)
    call handleLine
    endOfFile:
    
    call printMessage
    ; print the final r9 value as ascii
    ; in order to convert the numbers back to ascii we need to continously divide the register by 10 and
    ; stuff them backwards into our buffer. Ugh!
    mov rax, r9
    mov rdi, resultBuf
    add rdi, 11 ; offset by 11 since we set 12 bytes
    mov rbx, 10

    numToAscii:
        xor rdx, rdx
        div rbx
        add dl, '0' ; back into ascii land
        mov [rdi], dl
        dec rdi
        test rax, rax
        jnz numToAscii

    inc rdi ; since we overshot back one byte in the loop, set the pointer back to start of our buf
    mov rsi, rdi
    mov rdx, resultBuf
    add rdx, 12
    sub rdx, rsi
    mov rax, 1
    mov rdi, 1
    syscall

    ; 60 is the syscall for exit and rdi is the int for the program return
    mov rax, 60
    xor rdi, rdi
    syscall
    ; i mean the program is technically over here and if you dont do this it will still work but it will
    ; seg fault when the program counter iterates into a section of memory that isn't supposed to get executed.
    ; Bit of a funny way to tell the os you are done and it can have its toys back. Maybe leave this out if you
    ; hate your computer.

handleLine:
    ; if r13 is at zero we can finish up.
    cmp r13, 0
    jle endOfFile
    ; the statement below takes a single byte from the data (first ascii character) and places it into al
    ; which is the lowest 8 bits of the rax register.
    mov al, byte [rsi]

    ; Then we move the L character from our data address into another byte register
    mov r10b, [L]
    ; compare the two. ARE THEY SAME COMPUTER? computer please tell me are they the same
    cmp al, r10b
    ; if they are the same please jump to this other code (this is an if statement for computer)
    je setIsLeft
    afterLeft:
    ; check if R?
    mov r10b, [R]
    cmp al, r10b
    je setIsRight
    afterRight:
    ; ok now lets see if we can construct a multiple character number from a series of chars
    ; im going to store out current number into rcx, lets clear it out first
    xor rcx, rcx
    ; 64 bit reg for adding single number to accumulated value
    xor rdi, rdi

    atoiLoop:
        cmp al, 0xA ; end of line
        je finishLine
        ; call printMessage
        ; first turn ascii al reg into actual number
        sub al, '0'
        ; put 8 bit reg value into a 64 bit reg so we can add them later
        movzx rdi, al
        ; Before we inject character we multiply the binary by the base of the number we are adding (which is 10 in this case)
        ; this bumps the bits to the left the appropriate amount so we can inject the next number
        imul rcx, 10
        ; add single value to end
        add rcx, rdi
        call advanceCursor
        jmp atoiLoop

    ret

; here we are going to add the final value to our total and check if it hit 0 like the challenge wants us to do
finishLine:
    call advanceCursor
    
    ; now we're going to take our actual number stored in rcx and check if we need to turn the dial
    ; left or right based on what we stored in dl previously
    cmp dl, 0 ; LEFT
    je turnDialLeft

    cmp dl, 1 ; RIGHT
    je turnDialRight

; add 1 to overall dial = 0 counter
zeroCounter:
    ; we set r8 to zero manually here in case we jumped from the right turn where it could be 100 
    mov r8, 0
    add r9, 1
    jmp handleLine

; use these functions to flag the L or R found on a line for later once we add up the number and need to add or
; subtract if from the register holding the current value.
setIsLeft:
    mov dl, 0
    call advanceCursor
    jmp afterLeft

setIsRight:
    mov dl, 1
    call advanceCursor
    jmp afterRight

; left turn stuff
turnDialLeft:
    mov rax, rcx ; number to divide from our atoi
    mov rcx, 100 ; number to divide by
    xor rdx, rdx ; clear this because the remainder value gets put here

    div rcx ; what a strange way to divide something
    ; subtract dial number from remainder
    sub r8, rdx
    cmp r8, 0
    ; wahoo! it's a zero!
    je zeroCounter
    ; ruh roh! it's LESS than zero. That means we have to roll it back and subtract from 100
    jl subDial
    jmp handleLine

subDial:
    mov r11, 100
    ; this negative number will correctly reflect the rolling over from negative back down from 100
    add r11, r8
    ; move the correct dial value into our dial register
    mov r8, r11
    jmp handleLine

; right turn stuff
turnDialRight:
    add r8, rcx
    ; these are return registers for "div".
    mov rax, r8 ; number to divide
    mov rcx, 100 ; number to divide by
    xor rdx, rdx ; clear this because the remainder value gets put here

    div rcx ; what a strange way to divide something
    
    cmp rdx, 0 ; check if we landed on a clean 100s number aka 0
    je zeroCounter
    mov r8, rdx ; set the dial to the remainder
    jmp handleLine

; keep in mind that because rsi is storing the memory location of the beginning of our memory block,
; calling inc to increment it by 1 is actually incrementing it by a single byte (the size of one character)
; This means we can inc it and then reassign "al" to a single byte off the new "beginning". Aka our next
; character. Ok if you've made it this far you have my permission to start drinking your 3rd beer. Keep
; it light tho you are presumably at work. you need to stay serious.
advanceCursor:
    inc rsi
    mov al, byte [rsi]
    ; everytime we do this we should decrement the stored file size value in r13
    ; this way we will know if we've advanced the cursor to the end.
    dec r13 ; how many bytes are left to read
    ret

