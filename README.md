**welcome**

This is part 1 of advent of code implemented in x86_64 netwide assembly (nasm)
https://adventofcode.com/2025/day/1

comments are a true reflection of my twisted mind as i delve into the depths of the computer!

I assemble it like -> `nasm -g -f elf64 -l advent.lst advent.asm -o advent.o && ld advent.o -o advent`

Dont need the lst file tbh. Run this bad boy on x86 hardware via ec2 or something instead of messing around with a container if you are on an arm based machine.
