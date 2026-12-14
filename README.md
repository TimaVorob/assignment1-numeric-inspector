# Project: Numeric Inspector

## A. Project Overview

* **Description:** The assignment consists of assembly coding environment setup, program implementation, a report on said program, and an upload to a GitHub repository.
* **Purpose:** `numeric_inspector.asm` assesses the skill of storing and handling different types and sizes of data in assembly language via instruction mnemonics, memory, and registers.
* **Functionality Summary:** `numeric_inspector.asm` stores values and a constant in `section .data`, as well as uninitialised copies of those variables with future arithmetic operation results in `.bss`. It then copies values from memory to uninitialised variables using registers, performs several arithmetic operations, and displays the results in the output/debug window.

---

## B. Environment and Program Structure

* **Development Environment:** Simple Assembly (SASM) IDE, Netwide Assembler (NASM) syntax, and x86-64 architecture.
* **Program Sections:**
  * `.data` stores initialised global variables and constants.
  * `.bss` stores uninitialised global variables.
  * `.text` is the program's body containing executable instructions.
* **Program Entry Point (`section .text` -> `global main` -> `main:`):**
  * `section .text` tells the assembler (NASM) that what follows is executable machine code rather than data. Operating systems mark this memory section as readable and executable, but not writable.
  * `global main` exposes the `main` symbol to the external linker. By default, labels in NASM are local to the file, so marking `main` as global allows the linker to find it when combining your compiled object file with external libraries.
  * `main:` In standalone Linux assembly programs, the OS kernel looks for `_start` as the default entry point. However, because this code includes `io64.inc` (used in the SASM IDE), it is linked against the C Standard Library (`libc`). The C runtime provides the actual `_start` routine, initializes the environment and I/O buffers, and then calls `main`—which is why the program ends cleanly with `xor rax, rax` and `ret` instead of making a raw exit system call.
* **Registers vs. Memory:** Registers are located directly in the CPU. They are faster than RAM and storage (requiring a single clock cycle versus multiple cycles for memory operations), so they are used for immediate data transfer and manipulation. General-purpose registers hold 64 bits, whereas RAM/storage is used for larger amounts of data such as strings.

---

## C. Data Representation

### Declared Data Types and Sizes
NASM uses different directives to reserve exact amounts of memory depending on data size:
* `byte_value` uses `db` (Define Byte) — **1 byte (8 bits)**
* `word_value` uses `dw` (Define Word) — **2 bytes (16 bits)**
* `dword_value` uses `dd` (Define Doubleword) — **4 bytes (32 bits)**
* `qword_value`, `first_number`, `second_number`, and `signed_number` use `dq` (Define Quadword) — **8 bytes (64 bits)** each
* `MULTIPLIER equ 3` declares a **constant**. Unlike variables (`db`/`dw`/`dd`/`dq`), a constant takes no memory space at runtime—NASM replaces `MULTIPLIER` with `3` everywhere during assembly.

### Binary and Hexadecimal Representation
Computers store everything in binary (base 2), while hexadecimal (base 16) provides a shorter way to read binary since one hex digit equals 4 bits:
* `byte_value` = `42` (decimal) = `0x2A` (hex) = `00101010` (8-bit binary)
* `first_number` = `125` (decimal) = `0x7D` (hex) = `01111101` (8-bit binary)
* `second_number` = `8` (decimal) = `0x08` (hex) = `00001000` (8-bit binary)

### Signed Integer Representation
Unsigned integers only represent zero and positive numbers, while signed integers represent both positive and negative numbers using the most significant bit as a sign indicator (`0` for positive, `1` for negative). Negative numbers in x86-64 use **two's complement**:
1. Take positive `37` in 64-bit hex: `0x0000000000000025`
2. Flip all the bits (one's complement): `0xFFFFFFFFFFFFFFDA`
3. Add `1` to the result: `0xFFFFFFFFFFFFFFDB`

When `second_number` (`8`) is added to `-37`, the CPU performs normal binary addition and gets `0xFFFFFFFFFFFFFFE3`, which equals `-29` in two's complement.

### Little-Endian Representation of `qword_value`
x86-64 processors use little-endian byte ordering, meaning the least significant byte is stored first at the lowest memory address, and the most significant byte is stored last at the highest address. This makes it faster for the CPU to read smaller parts of a number without shifting addresses.

For `qword_value = 0x1122334455667788` starting at `[Base]`:
* `[Base + 0]`: `0x88` (least significant byte)
* `[Base + 1]`: `0x77`
* `[Base + 2]`: `0x66`
* `[Base + 3]`: `0x55`
* `[Base + 4]`: `0x44`
* `[Base + 5]`: `0x33`
* `[Base + 6]`: `0x22`
* `[Base + 7]`: `0x11` (most significant byte)

---

## D. Implementation and Results

### Data Transfer Instructions Used
* `MOV`: Copies data directly between registers and memory, requiring both operands to be the exact same size (e.g., moving `qword_value` into `RAX`, then moving `RAX` into the `.bss` copy). Moving a 32-bit value into a 32-bit register like `EAX` automatically zeroes out the upper 32 bits of `RAX`.
* `MOVZX` (Move with Zero-Extend): Used when loading smaller values (`byte_value` and `word_value`) into larger 64-bit registers. It copies the value into the lower bits and fills all upper bits with zeros.

### Arithmetic Instructions Implemented
* `ADD`: Adds the source operand to the destination operand (`125 + 8` and `-37 + 8`).
* `SUB`: Subtracts the source operand from the destination operand (`125 - 8`).
* `IMUL`: Performs signed multiplication between operands (`125 * 8`).
* `DIV`: Performs unsigned division on the 128-bit pair `RDX:RAX` by the divisor. `RAX` was loaded with `125` and `RDX` was cleared (`xor rdx, rdx`) before dividing by `8`, placing the quotient in `RAX` and the remainder in `RDX`.

### Expected vs. Actual Results

| Operation | Instruction | Expected Result | Actual Result |
| :--- | :--- | :--- | :--- |
| Load `byte_value` | `MOVZX` | `42` (`0x2A`) | `42` (`0x2A`) |
| Load `word_value` | `MOVZX` | `4660` (`0x1234`) | `4660` (`0x1234`) |
| Load `dword_value` | `MOV` | `305419896` (`0x12345678`) | `305419896` (`0x12345678`) |
| Load `qword_value` | `MOV` | `0x1122334455667788` | `0x1122334455667788` |
| Addition (`125 + 8`) | `ADD` | `133` | `133` |
| Subtraction (`125 - 8`) | `SUB` | `117` | `117` |
| Multiplication (`125 * 8`) | `IMUL` | `1000` | `1000` |
| Unsigned Division (`125 / 8`) | `DIV` | Quotient: `15`, Remainder: `5` | Quotient: `15`, Remainder: `5` |
| Signed Addition (`-37 + 8`) | `ADD` | `-29` | `-29` |

### Screenshots

**Memory 1**
![Memory 1](docs/screenshots/Memory1.png)

**Memory 2**
![Memory 2](docs/screenshots/Memory2.png)

**Registers**
![Registers](docs/screenshots/Registers.png)

---

## E. Instructions to Assemble and Run

* **IDE:** Simple Assembly (SASM)
* **Syntax:** NASM
* **Mode:** x64 (x86-64 architecture)
* **Source File:** `src/numeric_inspector.asm`

### Steps
1. Open the SASM IDE on your computer.
2. Go to **Settings** -> **Build**, confirm **Mode** is set to `x64` and **Assembler** is set to `NASM`, then click **OK**.
3. Click **File** -> **Open** and open `numeric_inspector.asm` from the `src` folder.
4. Click **Build** -> **Build and run** to assemble and execute the program.
5. To inspect registers and memory directly, set a breakpoint near the end of `main:`, press **F5** (Debug), and open **Registers** and **Memory** under the **View** menu.

---

## F. Reflection

I learned much more about computer architecture and memory handling, since working in a lower-level language requires a better understanding of hardware for efficient, working code. Completing this assignment gave me a clearer mental model of how these parts interact: memory serves as storage for variables and data, registers act as the active workspace where data is manipulated, and instructions define the operations registers execute.

While implementing the program, I encountered difficulties learning NASM syntax and the reasoning behind its conventions—such as the difference between `MOV` and `MOVZX`, matching operand sizes, and clearing `RDX` before division. High-level languages are much easier to read and write because their syntax abstracts away low-level data movement and register management.

---

## Data Representation Analysis (Q&A)

1. **Difference between binary, decimal, and hexadecimal:** Their bases (number of unique digits) differ. Binary is base 2 (`0`, `1`), decimal is base 10 (`0–9`), and hexadecimal is base 16 (`0–9`, `A–F`).
2. **Convert 42 from decimal to binary and hexadecimal:**
   * **Binary:** `42` needs 6 bits ($2^5 < 42 < 2^6$). Subtracting powers of 2 gives $32 + 8 + 2 = 2^5 + 2^3 + 2^1$, which is `101010` (or `00101010` in 8-bit).
   * **Hexadecimal:** Dividing by 16 gives $2 \times 16 + 10$ ($10 = \text{A}$), which is `0x2A`.
3. **Bits per data size:** Byte = `8` bits, word = `16` bits, doubleword = `32` bits, quadword = `64` bits.
4. **Signed vs. unsigned integers:** Signed integers store both negative and positive values using two's complement (with `0` counted on the positive side, making the minimum negative magnitude 1 larger than the maximum positive value). Unsigned integers start at `0` and represent only non-negative numbers, doubling the maximum positive ceiling.
5. **Two's complement representation:** Invert every bit of the positive binary number (one's complement) and add `1`. The most significant bit acts as the sign indicator (`0` for $\ge 0$, `1` for $< 0$).
6. **Why x86-64 uses little-endian byte ordering:** x86-64 inherits little-endianness from earlier Intel/Datapoint processors. Storing the least significant byte at the lowest address allows casting larger integer pointers to smaller types without calculating address offsets, and lets multi-byte arithmetic start directly at the lowest address.
7. **CPU register vs. memory location:** A register is built into the CPU, operates in ~1 clock cycle, holds 64 bits (8 bytes), and is addressed by name (`RAX`, `RBX`, etc.). RAM memory sits off-CPU, takes many clock cycles to access, holds gigabytes of space, and is accessed via numerical memory addresses.
8. **What happens when loading with `MOVZX`:** A smaller source operand (8-bit or 16-bit) is copied into the lower bits of a larger register, and all remaining upper bits up to bit 63 are padded with `0`s.
9. **Difference between `MOV` and `MOVZX`:** `MOV` copies data between operands of the exact same size, whereas `MOVZX` copies a smaller unsigned integer into a larger destination register and zero-extends the upper bits.
10. **Role of instruction pointer and general-purpose registers:** The instruction pointer (`RIP`) controls program execution flow by tracking the memory address of the next instruction to execute (including jumps and loops). General-purpose registers (`RAX`, `RBX`, `RCX`, etc.) hold operands, perform arithmetic/logic, and transfer data to and from memory.unsigned integers.
10-Instruction pointers control the flow of the program, be it linear, or have it conditional statements and loops. General-purpose registers follow the instructions and operate the memory. Program cannot run without either of those.
