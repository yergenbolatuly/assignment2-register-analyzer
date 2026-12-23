# Assignment 2 - Register and Memory Operations Analyzer

**Author:** Yergenbolatuly Yernur, IT-2608
**Course:** Assembly programming
**Source file:** `src/register_analyzer.asm`

## A. Project Overview

This assignment is about registers, addressing modes, processor flags and bitwise operations in NASM. Register and Memory Operations Analyzer is a small program that changes parts of registers, reads an array from memory in different ways, and shows what happens with the flags after calculations. It does not print anything to the console, so all results are checked in the SASM debugger.

Implemented parts:

- **Registers:** loading values of different sizes and changing parts of RAX, RBX, RCX and RDX.
- **Addressing:** register, immediate, direct, indirect, based-indexed and displacement addressing with the array `numbers`.
- **Flags:** `25 - 25`, `3 - 5` and `127 + 1` to see ZF, CF, SF and OF.
- **Bitwise operations:** `AND`, `OR`, `XOR` and `NOT` with `0x3C` and `0x0F`.

The results are saved in variables in `.bss`.

## B. Register Organization

### General-purpose registers

A register is a small place for a value inside the CPU, so it is very fast. x86-64 has 16 general-purpose registers of 64 bits: RAX, RBX, RCX, RDX, RSI, RDI, RBP, RSP and R8-R15. In my program I use four of them:

- `RAX` - for the experiments, calculations and values loaded from memory.
- `RBX` - holds the address of the array.
- `RCX` - holds the index of an element.
- `RDX` - for the size experiment and one constant.

RBX and RBP must have the same values when `main` ends, that is why I save them with `push` at the start and restore them with `pop` at the end.

Each register has names for its smaller parts. These are not separate registers, just parts of the same one:

| 64-bit | 32-bit | 16-bit | High byte (bits 8-15) | Low byte (bits 0-7) |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

For example, if RAX = `0x123456789ABCDEF0`, then EAX = `0x9ABCDEF0`, AX = `0xDEF0`, AH = `0xDE` and AL = `0xF0`.

### Experiment with RAX

| Instruction | RAX after it (SASM) | What changed |
|---|---|---|
| `mov rax, 0x123456789ABCDEF0` | 0x123456789ABCDEF0 | all 8 bytes |
| `mov al, 0x55` | 0x123456789ABCDE55 | only the lowest byte |
| `mov ax, 0x1122` | 0x123456789ABC1122 | only the lowest 2 bytes |
| `mov eax, 0xAABBCCDD` | 0x00000000AABBCCDD | lowest 4 bytes, and the upper 4 became 0 |

Writing to AL or AX does not touch the other bits. EAX is different, because in x86-64 any write to a 32-bit register automatically sets the upper 32 bits to 0. It is made this way so the result does not depend on the old value of the register.

The other registers work the same: `mov bh, 0x55` changes only bits 8-15 of RBX, `mov cx, 0x1122` changes only the lowest 16 bits of RCX, and `mov edx, 0xAABBCCDD` clears the upper half of RDX.

RAX at the start:

![RAX at the start](docs/screenshots/rax_1_start.png)

After writing to AL:

![RAX after AL](docs/screenshots/rax_2_al.png)

After writing to AX:

![RAX after AX](docs/screenshots/rax_3_ax.png)

After writing to EAX (SASM does not show the zeros on the left, so it is just `0xaabbccdd`):

![RAX after EAX](docs/screenshots/rax_4_eax.png)

### Special-purpose registers

| Register | Name | Role |
|---|---|---|
| RIP | Instruction Pointer | address of the next instruction |
| RFLAGS | Processor Flags | flags about the result of the last operation |
| RSP | Stack Pointer | address of the top of the stack, changes with `push` and `pop` |
| RBP | Base Pointer | fixed point of the function's stack frame |
| CS | Code Segment | segment of the code |
| DS | Data Segment | segment of the data |
| SS | Stack Segment | segment of the stack |
| ES | Extra Segment | additional data segment |

For normal calculations we use RAX, RBX, RCX, RDX, RSI, RDI and R8-R15. RSP and RBP are also general-purpose, but usually they are busy with the stack. RIP, RFLAGS and the segment registers have special purposes. In 64-bit mode CS, DS, SS and ES are almost not used for addresses, and my program does not change them.

### How RIP changes

| Moment | RIP | RSP |
|---|---|---|
| before `mov rax, [value_a]` | 0x4014E5 | 0x60FE58 |
| after it | 0x4014EC | 0x60FE58 |

RIP became bigger by 7, because this instruction takes 7 bytes in memory. So RIP moves by the length of each instruction, and different instructions have different lengths. RSP did not change, because `mov` does not use the stack here.

![RIP before](docs/screenshots/rip_before.png)

![RIP after](docs/screenshots/rip_after.png)

## C. Addressing Modes

The addressing mode shows where the operand is: in a register, in the instruction itself or in memory. In NASM the destination is written first and the source is second.

| Mode | Instruction | Source | Destination |
|---|---|---|---|
| Register | `mov rax, rbx` | register RBX | RAX |
| Immediate | `mov rcx, 100` | number 100 | RCX |
| Immediate | `mov rdx, 0x1234` | number 0x1234 | RDX |
| Direct memory | `mov rax, [numbers]` | memory at the label `numbers` | RAX |
| Register indirect | `mov rax, [rbx]` | memory at the address in RBX | RAX |
| Based-indexed | `mov rax, [rbx + rcx*8]` | memory at RBX + RCX * 8 | RAX |
| Displacement | `mov rax, [rbx + 8]` | memory at RBX + 8 | RAX |
| Indexed with displacement | `mov rax, [rbx + rcx*8 + 24]` | memory at RBX + RCX * 8 + 24 | RAX |

A register operand is a value inside a register, and it can change while the program works. An immediate operand is a constant written directly in the instruction.

### How the address is calculated

**Address = base + index * scale + displacement**

- **Base** - the address where the array starts, it is in RBX.
- **Index** - the number of the element, it is in RCX.
- **Scale** - the size of one element. It is 8 here, because `dq` takes 8 bytes.
- **Displacement** - a constant number of bytes that we add.

For example, for the fifth element RCX = 1 and the instruction is `mov rax, [rbx + rcx*8 + 24]`. We get 1 * 8 + 24 = 32 bytes from the start of the array, and 32 / 8 = 4, so it is `numbers[4]` = 50.

`lea rbx, [numbers]` puts the address of the array into RBX and does not read memory. `mov rax, [numbers]` goes to this address and takes the value.

### Results

| Element | Offset (bytes) | Expected | Actual (SASM) | Memory variable |
|---|---|---|---|---|
| numbers[0], direct | 0 | 10 | 10 | direct_result |
| numbers[0], indirect | 0 | 10 | 10 | indirect_result |
| numbers[1] | 8 | 20 | 20 | second_element |
| numbers[2], index 2 | 16 | 30 | 30 | indexed_third |
| numbers[2], index and displacement | 16 | 30 | 30 | third_element |
| numbers[3] | 24 | 40 | 40 | indexed_fourth |
| numbers[4] | 32 | 50 | 50 | fifth_element |

All actual values match the expected ones.

![array and loaded elements](docs/screenshots/memory_addressing.png)

## D. Processor Flags

- **ZF** is 1 when the result is zero.
- **CF** is 1 when there was a carry or borrow in unsigned arithmetic.
- **SF** is the same as the highest bit of the result.
- **OF** is 1 when the signed result does not fit.

| Operation | Result | ZF | CF | SF | OF |
|---|---|---|---|---|---|
| 25 - 25 | 0 | 1 | 0 | 0 | 0 |
| 3 - 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |

SASM shows only the flags that are 1 in `eflags`, so if a flag is not in the list, it is 0. I checked them right after each operation. The next instruction is `mov`, and it does not change flags.

**25 - 25.** The numbers are the same, so the result is 0 and ZF = 1.

![flags after 25 - 25](docs/screenshots/flags_zero.png)

**3 - 5.** For unsigned numbers we cannot subtract 5 from 3, so the CPU takes a borrow and CF = 1. AX becomes `0xFFFE`, in binary it is `1111 1111 1111 1110`. The highest bit is 1, that is why SF = 1. As a signed number it is -2, which is the correct answer, so OF = 0.

![flags after 3 - 5](docs/screenshots/flags_carry_sign.png)

**127 + 1.** A signed byte can hold numbers from -128 to 127. 127 is `0111 1111`, and after adding 1 it becomes `1000 0000`, which is -128 and not 128. Two positive numbers gave a negative one, so OF = 1 and SF = 1.

![flags after 127 + 1](docs/screenshots/flags_overflow.png)

**Signed overflow and unsigned carry:** The CPU does not know if our numbers are signed or unsigned, so it sets both flags and we look at the one we need. CF means the result does not fit as unsigned, and OF means it does not fit as signed. In 127 + 1 the result 128 fits in an unsigned byte (up to 255), so CF = 0, but it does not fit in a signed byte, so OF = 1. In 3 - 5 it is the opposite.

The combinations are different because each flag checks its own thing: is the result zero, was there a borrow, what is the highest bit, and does the signed result fit.

## E. Bitwise Operations

| Operation | Operand A | Operand B | Result (hex) | Result (binary) |
|---|---|---|---|---|
| AND | 0x3C = 0011 1100 | 0x0F = 0000 1111 | 0x0C | 0000 1100 |
| OR | 0x3C = 0011 1100 | 0x0F = 0000 1111 | 0x3F | 0011 1111 |
| XOR | 0x3C = 0011 1100 | 0x0F = 0000 1111 | 0x33 | 0011 0011 |
| NOT | 0x3C = 0011 1100 | - | 0xC3 | 1100 0011 |

Bits are counted from right to left, starting from 0.

- **AND** keeps a bit only if it is 1 in both numbers. Here only bits 2 and 3 stay set.
- **OR** - one 1 is enough, it does not matter in which number. That is why bits 0 to 5 are all set.
- With **XOR** we see where the numbers differ: bits 0, 1, 4 and 5 are 1 in the result, and equal bits give 0.
- **NOT** needs only one operand and just flips it, so every 0 becomes 1 and every 1 becomes 0.

`AND`, `OR` and `XOR` set ZF and SF by the result and make CF and OF 0. `NOT` does not modify flags, it is defined this way in x86 and just inverts the bits. In my screenshots `eflags` is `0x206` both after XOR and after NOT.

In the screenshots RAX is `0xff0c`, `0xff3f`, `0xff33` and `0xffc3`. The result is only in AL (the last two digits), and `ff` in AH is left from 3 - 5.

AND:

![AND](docs/screenshots/bitwise_and.png)

OR:

![OR](docs/screenshots/bitwise_or.png)

XOR:

![XOR](docs/screenshots/bitwise_xor.png)

NOT:

![NOT](docs/screenshots/bitwise_not.png)

Results in memory:

![results in memory](docs/screenshots/memory_results.png)

## F. Instructions to Compile and Run

**Environment:** SASM 3.16.0, NASM, x64 mode, Windows 11.

1. Install SASM 3.16.0 (github.com/Dman95/SASM/releases). NASM and gcc are included.
2. Open SASM: **Settings -> Settings -> Build**: Mode = **x64**, Assembler = **NASM**, then OK.
3. Open `src/register_analyzer.asm` (**File -> Open**).
4. Build: **Build -> Build (Ctrl+F9)**. The Build log must show no errors.
5. Run: **Build -> Run (F9)**. The program prints nothing, which is expected.
6. Debug: **Debug -> Debug (F5)**, step through the code with **F10**.
7. Open **Debug -> Show registers** and **Debug -> Show memory**. In the memory window type a variable name (for example `and_result`), choose **Hex** and size **b** (1 byte). For `numbers` choose size **q** and array size **5**.

## G. Reflection

The most useful part for me was to watch RAX in the debugger after each `mov`. After `mov al, 0x55` and `mov ax, 0x1122` only the end of the number changed, but after `mov eax, 0xAABBCCDD` the whole upper half became 0. The same thing explains the bitwise part: after `and al, [bit_b]` RAX was `0xff0c` and not `0x0c`, because `and` changed only AL, and `ff` in AH was left from `3 - 5`. So I have to look at the register I really use, not at the whole RAX.

With the array the main thing is to count bytes and not elements. In `[rbx + rcx*8 + 24]` RCX is 1, but it loads `numbers[4]`, because 1 * 8 + 24 = 32 bytes. The memory window also needs the correct size: with `q` it shows 10, 20, 30, 40, 50, but with `d` it reads 4 bytes and shows 10, 0, 20, 0, 30. For the flags I had to stop right after `sub` or `add`, before the next arithmetic instruction changes them. `3 - 5` and `127 + 1` show the difference between CF and OF well: the first one gives CF = 1 and OF = 0, and the second one gives CF = 0 and OF = 1.