PROJECT: NUMERIC INSPECTOR

PROJECT OVERVIEW
Description:

-The assignment consists of assembly coding environment setup, program implementation, a report on said program, and an upload to GitHub repository.

Purpose:

-numeric_inspector.asm has a purpose of assessing the skill of storing and handling different types and sizes of data in assembly language via instruction mnemonics, memory and registers.

Functionality summary:

-numeric_inspector.asm stores values and a constant in section .data, as well as uninitialised copies of those variables with future arithmetic operation results in .bss. Then it copies values from memory to uninitialised values using registers, performs several arithmetic operations and prints completed copies of the variables with the results of arithmetic operations in output window.

Environment and program structure

-Development environment used is Simple Assembly (SASM) IDE. The Netwide Assembler (NASM) syntax, as well as x86-64 architecture was used.

-Program sections are ".data", ".bss" and ".text". ".data" stores initialised global variables and constants, ".bss" stores uninitialised globals, while .text is the program's body that has instructions in it.

-Program's entry point is "section .text" -> "global main" -> "main:".
"section .text" tells the assembler (NASM) that what follows is executable machine code rather than data. Operating systems mark this memory section as readable and executable, but not writable.

"global main" exposes the main symbol to the external linker. By default, labels in NASM are local to the file, but marking main as global allows the linker to find it when combining your compiled object file with external libraries.

"main:" In standalone Linux assembly programs, the OS kernel (program that links software to hardware of the computer) looks for "_start" as the default entry point. However, because this code includes "io64.inc" (used in the SASM IDE), it is linked against the C Standard Library (libc). When linking with libc, the C runtime provides the actual _start routine, initializes the environment and I/O buffers, and then calls main—which is why the program also ends cleanly with "xor rax, rax" and ret (returning 0 to the C runtime) instead of making a raw exit system call.

-Registers are located directly in the CPU. They are faster than RAM and storage (need just a single clock cycle for work versus four for memory operations), and that is why they are used for immediate data transfer and usage. General purpose registers have less space than other memory - 64 bits for general purpose registers. This is why storage is used for storing larger amounts of data, for example - strings.

Data Representation

Declared data types and their sizes:

-NASM uses different directives to reserve exact amounts of memory depending on how big the data is. In numeric_inspector.asm, four main sizes are declared in section .data:

-byte_value uses "db" (Define Byte), which takes 1 byte (8 bits) of memory.

-word_value uses "dw" (Define Word), which takes 2 bytes (16 bits).

-dword_value uses "dd" (Define Doubleword), which takes 4 bytes (32 bits).

-qword_value, first_number, second_number, and signed_number all use "dq" (Define Quadword), which takes 8 bytes (64 bits) each.

-There is also a constant "MULTIPLIER equ 3". Unlike variables declared with db/dw/dd/dq, a constant does not take any memory space at runtime—NASM just replaces the name MULTIPLIER with the number 3 everywhere in the code during assembly.

Binary and hexadecimal representation:

-Computers store everything in binary (base 2), while hexadecimal (base 16) is used as a shorter way to read binary since one hex digit equals 4 bits.

-byte_value is 42 in decimal, which is 0x2A in hexadecimal and 00101010 in 8-bit binary.

-first_number is 125 in decimal, which is 0x7D in hexadecimal and 01111101 in 8-bit binary.

-second_number is 8 in decimal, which is 0x08 in hexadecimal and 00001000 in 8-bit binary.

Signed integer representation:

-Unsigned integers only represent zero and positive numbers, while signed integers can be both positive and negative by using the leftmost bit (most significant bit) as a sign indicator (0 for positive, 1 for negative).

-Negative numbers in x86-64 are stored using two's complement. To get signed_number (-37) in 64-bit two's complement:

Take positive 37 in 64-bit hex: 0x0000000000000025.

Flip all the bits (one's complement): 0xFFFFFFFFFFFFFFDA.

Add 1 to the result: 0xFFFFFFFFFFFFFFDB.

-When second_number (8) is added to -37, the CPU performs normal binary addition and gets 0xFFFFFFFFFFFFFFE3, which equals -29 in two's complement.

Little-endian representation of qword_value:

-x86-64 processors use little-endian byte ordering, which means the least significant byte (the right-most byte) is stored first at the lowest memory address, and the most significant byte is stored last at the highest address. This makes it faster for the CPU to read smaller parts of a number without shifting addresses.

-For qword_value = 0x1122334455667788, if it starts at memory address [Base], the bytes are placed in memory in reverse order like this:
-[Base + 0]: 0x88 (least significant byte)
-[Base + 1]: 0x77
-[Base + 2]: 0x66
-[Base + 3]: 0x55
-[Base + 4]: 0x44
-[Base + 5]: 0x33
-[Base + 6]: 0x22
-[Base + 7]: 0x11 (most significant byte)

Implementation and Results

Data transfer instructions used:

-"MOV" copies data directly between registers and memory, requiring both operands to be the exact same size (for example, moving qword_value into a 64-bit register like RAX, then moving RAX into the .bss copy). Note that moving a 32-bit value into a 32-bit register (like EAX) automatically zeroes out the upper 32 bits of the 64-bit RAX register.

-"MOVZX" (Move with Zero-Extend) is used when loading smaller values (byte_value and word_value) into larger 64-bit registers. It copies the value into the lower bits and fills all remaining upper bits with zeros so old garbage data in the register does not ruin the number.

Arithmetic instructions implemented:

-"ADD" adds the source operand to the destination operand. It was used to add first_number and second_number (125 + 8), and also to add second_number to signed_number (-37 + 8).

-"SUB" subtracts the source operand from the destination operand (125 - 8).

-"IMUL" performs signed multiplication between operands (125 * 8).

-"DIV" performs unsigned division. In 64-bit mode, DIV divides the 128-bit pair RDX:RAX by the given operand, so RAX was loaded with 125 and RDX was cleared to 0 ("xor rdx, rdx") before dividing by 8. After DIV runs, the quotient is stored in RAX and the remainder is stored in RDX.

|Operation|Instruction|Expected Result|Actual Result|
|---|---|---|---|
|Load byte_value|MOVZX|42 (0x2A)|42 (0x2A)|
|Load word_value|MOVZX|4660 (0x1234)|4660 (0x1234)|
|Load dword_value|MOV|305419896 (0x12345678)|305419896 (0x12345678)|
|Load qword_value|MOV|0x1122334455667788|0x1122334455667788|
|Addition (125 + 8)|ADD|133|133|
|Subtraction (125 - 8)|SUB|117|117|
|Multiplication (125 * 8)|IMUL|1000|1000|
|Unsigned Division (125 / 8)|DIV|Quotient: 15, Remainder: 5|Quotient: 15, Remainder: 5|
|Signed Addition (-37 + 8)|ADD|-29|-29|

SCREENSHOTS
![Memory 1](docs/screenshots/Memory1.png)
![Memory 2](docs/screenshots/Memory2.png)
![Registers](docs/screenshots/Registers.png)

Instructions to Assemble and Run

Environment configuration:

-IDE used: Simple Assembly (SASM)

-Syntax: NASM

-Mode: x64 (x86-64 architecture)

-Source file: src/numeric_inspector.asm

How to open, assemble, and run:

1-Open the SASM IDE on your computer.

2-Go to "Settings" -> "Build" in the top menu, make sure the Mode is set to "x64" and the Assembler is set to "NASM", then click "OK".

3-Click "File" -> "Open" and open "numeric_inspector.asm" from the "src" folder.

4-To assemble and run normally, click "Build" -> "Build and run" and check the output window at the bottom.

5-To inspect registers and memory directly, set a breakpoint near the end of "main:" (by clicking the margin next to the line number), press "debug" in interface or F5 to start debugging, open the "Registers" and "Memory" panels under the "View" menu.

Reflection:

I learned much more about computer architecture and memory handling, hence working in lower level language requires a better understanding of it for efficient, or at least working code. Beginning of understanding of the mnemonics, conventions and section types is a given. After completing this assignment I see memory as the place for storing variables and data for a program, registers as active environment where this data is being manipulated, and instructions as something that the registers follow.

While implementing the program I had difficulties with learning new syntax and the reasons behind using the conventions of this syntax, for example - difference between MOV and MOVZX, sizes of registers, and so on. Higher level languages' syntax is much easier in comprehending than lower levels' ones considering the equal amount of experience in both situations. They also unburden the programmer by implementing most data manipulation operations beforehand, or compressing them into much shorter syntax.

Questions and answers:

1-Bases of those systems are different - the amount of symbols used to represent the numbers. Binary has only two (0, 1), decimal has ten (0-9), hexadecimal has sixteen (0-9, A, B, C, D, E, F).

2-42 needs 6 bits to be represented in binary (2^5<42<2^6). One can subtract the largest possible bits until we get zero and mark them as 1s, those are the sixth, fourth and second bit (42-2^5*1-2^3*1-2^1*1=0) -> 101010.
Same for hex, but with complements of 16, which can also be many in one digit (42 - 16^1*2 - A) -> 2A.

3-Byte = 8 bits, word = 16 bits, doubleword = 32 bits, quadword = 64 bits.
4-Signed integers are stored with both negative and positive sign. Zero is counted towards positive integers, so the absolute value of the smallest signed integer is bigger than the absolute value of the biggest integer by one. Unsigned integers start at zero and only the integers with positive sign are stored, so the ceiling is twice as high.

5-Negative integer is represented by inverting all the bits of a positive integer and adding 1. The most significant bit is treated as a sign identificator, as a result. If it is 0, then integer >= 0, if it is 1, then integer < 0.

6-x86-64 architecture shares little-endianness with it's ancestors - up to Datapoint 2200, from which the convention had started. Little-ednianness was a way to save memory on operations like casting a pointer of a bigger size memory integer to a smaller one - it would require memory offsets equal to the difference in bytes' sizes. Arithmetics usually start from the smallest byte, too, so it was a way to avoid constantly jumping to the first bit from the last one.

7-A register is embedded into CPU, hence, is faster (1 clock cycle per operation), has 8 bytes of dedicated memory, and is expensive to produce. Has itself as the memory adress. A memory location lies off-CPU, slow because of it (up to hundreds of clock cycles per operation), has megabytes, gigabytes-and more-of memory, and are much cheaper relative to registers. Has a lot of memory adresses.

8-Value's size must be less than that of a register. After copying a value all upper untouched bits are being padded with zeroes - up to 64th bit.

9-MOV copies the values of the same size's operands, while MOVZX takes a value strictly smaller, and fills untouched upper bits with zeroes. It's strictly for registers, and takes only unsigned integers.

10-Instruction pointers control the flow of the program (store the next instruction's adress), be it linear, or have it conditional statements and loops. General-purpose registers follow the instructions and operate the memory. Program cannot run without either of those.
