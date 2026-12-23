# Assignment 2 - Register and Memory Operations Analyzer

**Mukhammed Temirbek · IT-2605**

## A. Project overview

I used NASM x86-64 and the SASM debugger to see how instructions change registers, memory, flags and individual bits.

## B. Register organization

I loaded 100, 250 and 500 into `RAX`, `RBX` and `RCX`. Then I wrote `0x3A` to `AL` and `0x1234` to `DX`.

[View the first register values in SASM](docs/screenshots/01-register-assignment.png)

Each row shows parts of one general-purpose register. For example, when `DX` is `0x1234`, `DH` is `0x12` and `DL` is `0x34`.

| 64 bits | Low 32 bits | Low 16 bits | Bits 15–8 | Bits 7–0 |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

### Changing RAX

| Instruction | RAX after the instruction | SASM |
|---|---|---|
| `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` | [Initial value](docs/screenshots/02-rax-initial.png) |
| `mov al, 0x55` | `0x123456789ABCDE55` | [After AL](docs/screenshots/03-rax-al.png) |
| `mov ax, 0x1122` | `0x123456789ABC1122` | [After AX](docs/screenshots/04-rax-ax.png) |
| `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` | [After EAX](docs/screenshots/05-rax-eax.png) |

Writing to `AL` changed one byte. Writing to `AX` changed two. In x86-64, a write to `EAX` clears the upper 32 bits of `RAX` because the CPU zero-extends the result to 64 bits.

The same rules apply to the other registers. Here are their last four hex digits.

| SASM experiment | BX | CX | DX |
|---|---|---|---|
| [Write to BH, CL and DH](docs/screenshots/06-registers-8bit.png) | 11F0 | DE22 | 33F0 |
| [Write to BX, CX and DX](docs/screenshots/07-registers-16bit.png) | 4455 | 6677 | 8899 |
| [Write to EBX, ECX and EDX](docs/screenshots/08-registers-32bit.png) | 00FA | 0064 | 1234 |

### Special-purpose registers

| Register | What it does |
|---|---|
| RIP | Holds the address of the next instruction to run. |
| RSP | Points to the top of the stack. Pushing RBX lowers RSP by 8 bytes. Popping RBX raises it by 8. |
| RBP | Can mark a fixed position in the current stack frame. |
| RFLAGS | Stores status and control flags. SASM shows the lower 32 bits as EFLAGS. |
| CS | Selects the code segment. |
| DS | Selects the default data segment. |
| SS | Selects the stack segment. |
| ES | Selects an extra data segment, traditionally used by string instructions. |

Between the first two flag screenshots, RIP advanced from `0x4015C0` to `0x4015C8` over two instructions. RSP stayed at `0x60FE60`.

## C. Addressing modes

The destination comes first. The source can be a register or a constant written directly in the instruction.

| Instruction | Source | Destination | Mode |
|---|---|---|---|
| `mov rax, rbx` | RBX | RAX | Register |
| `mov rcx, 100` | 100 | RCX | Immediate |
| `mov rdx, 0x1234` | 0x1234 | RDX | Immediate |

The array holds `10, 20, 30, 40, 50`. Each `dq` takes 8 bytes. `lea rbx, [numbers]` loads the address. `mov rax, [rbx]` reads the first value.

| Mode | Memory operand | Saved in | Value |
|---|---|---|---:|
| Direct | `[numbers]` | direct_first | 10 |
| Register indirect | `[rbx]` | indirect_first | 10 |
| Based-indexed | `[rbx + rcx*8]` | indexed_third | 30 |
| Base with displacement | `[rbx + 8]` | second_value | 20 |
| Base with displacement | `[rbx + 16]` | third_value | 30 |
| Indexed with displacement | `[rbx + rcx*8 + 16]` | fifth_value | 50 |

**Address = base + index × scale + displacement.** For the fifth value, the offset from RBX is `2 × 8 + 16 = 32` bytes. That skips four numbers and reaches 50.

[View all six values in SASM](docs/screenshots/09-addressing-modes.png)

## D. Processor flags

I checked EFLAGS after each calculation.

| Operation and screenshot | Result | ZF | CF | SF | OF | EFLAGS |
|---|---|---:|---:|---:|---:|---|
| [25 − 25 in RAX](docs/screenshots/10-zero-flag.png) | 0 | 1 | 0 | 0 | 0 | `0x246` |
| [3 − 5 in AX](docs/screenshots/11-carry-sign-flags.png) | `0xFFFE` | 0 | 1 | 1 | 0 | `0x293` |
| [127 + 1 in AL](docs/screenshots/12-overflow-flag.png) | `0x80` | 0 | 0 | 1 | 1 | `0xA92` |

- **ZF (Zero Flag)** was set because 25 − 25 gave zero.
- **CF (Carry Flag)** shows an unsigned carry or borrow. Subtracting 5 from 3 needed a borrow.
- **SF (Sign Flag)** copies the highest result bit. It was 1 for `0xFFFE`, which is −2 in signed 16-bit form.
- **OF (Overflow Flag)** was set because 127 + 1 exceeded the signed byte limit. The result still fit in an unsigned byte, so CF stayed clear.

SASM showed `0xFF80` in RAX. The addition used only AL, so I read the last byte, `0x80`.

## E. Bitwise operations

I reloaded `0x3C` into AL before each test. The second input was `0x0F`.

| Operation and screenshot | A (binary) | B (binary) | Result (binary) | Result (hex) |
|---|---|---|---|---|
| [AND](docs/screenshots/13-and.png) | 00111100 | 00001111 | 00001100 | `0x0C` |
| [OR](docs/screenshots/14-or.png) | 00111100 | 00001111 | 00111111 | `0x3F` |
| [XOR](docs/screenshots/15-xor.png) | 00111100 | 00001111 | 00110011 | `0x33` |
| [NOT](docs/screenshots/16-not.png) | 00111100 | — | 11000011 | `0xC3` |

Counting from bit 0 on the right, I got these results.

- **AND** kept bits 2 and 3, where both inputs had a 1.
- **OR** set bits 0 through 5, where either input had a 1.
- **XOR** kept bits 0, 1, 4 and 5, where the inputs differed.
- **NOT** flipped every bit of the first input.

AND, OR and XOR update ZF and SF and clear CF and OF. By design, NOT changes only the operand and leaves the flags alone.

## F. How to compile and run

1. Open SASM on Windows and select NASM with x64 mode.
2. Open [register_analyzer.asm](src/register_analyzer.asm) and build the program.
3. Set a breakpoint one line after the instruction you want to check.
4. Start debugging. Check the registers and the saved values in the Memory window.
5. Pause at `pop rbx` to see the four saved bytes. Continue to finish. The console stays blank.

## G. Reflection

I couldn't find DX in SASM at first. Then I learned to read the last four hex digits of RDX. I also saw why each step through the array takes 8 bytes.

The flags helped me tell a borrow from signed overflow. I could use AND to check a single permission bit.
