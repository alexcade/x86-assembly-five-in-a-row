# x86 Assembly 5-in-a-Row Game Engine

![Assembly](https://img.shields.io/badge/Assembly-x86%20(32--bit%20MASM)-555555?style=flat-square&logo=intel&logoColor=white)
![C Interop](https://img.shields.io/badge/Interop-C%20(cdecl)-A8B9CC?style=flat-square&logo=c&logoColor=black)
![Architecture](https://img.shields.io/badge/Architecture-IA--32%20Flat%20Model-blue?style=flat-square)
![Domain](https://img.shields.io/badge/Domain-Low--Level%20Systems-darkgreen?style=flat-square)

A low-level implementation of the core game engine for a **10×10 5-in-a-Row (Gomoku)** board game written in **32-bit x86 Assembly (MASM syntax)** and engineered to interoperate seamlessly with a **C** host application via the standard `cdecl` calling convention.

---

## Table of Contents
- [Overview](#overview)
- [C / Assembly ABI & Shared Memory Interface](#c--assembly-abi--shared-memory-interface)
- [Subroutine Architecture](#subroutine-architecture)
- [Low-Level Engineering & Optimization Highlights](#low-level-engineering--optimization-highlights)
- [Repository Structure & Build Context](#repository-structure--build-context)
- [Author](#author)

---

## Overview

This project decouples high-level terminal I/O primitives (provided by a C runtime wrapper) from performance-critical game state management, memory indexing, input polling, and win-condition scanning written directly in x86 assembly.

**Primary engineering goals:**
* Implement deterministic 2D matrix traversal and coordinate mapping in flat 32-bit memory without relying on high-level abstractions.
* Enforce strict **C / Assembly ABI compliance** (`cdecl` stack frame setup, parameter passing via the stack, and callee-saved register preservation).
* Optimize arithmetic operations using bitwise shifts (`shl`) and direct base-plus-index memory addressing.
* Prevent out-of-bounds memory accesses when scanning board perimeters and 8-neighborhood cells.

---

## C / Assembly ABI & Shared Memory Interface

The assembly module (`game_logic.asm`) communicates with the C driver through explicit symbol imports and exports under `.MODEL FLAT, C`:

### 1. External C Functions (`PROTO C`)
* `printChar_C(SDWORD value)`: Renders a single ASCII character at the current terminal cursor position.
* `gotoxy_C(SDWORD row, SDWORD col)`: Moves the console cursor to screen coordinates `(row, col)`.
* `getch_C()`: Captures a raw keyboard keystroke without echo.

### 2. Shared Global State (`extern C`)
* **Board & Indexing:** `mBoard` (`BYTE` 10×10 flat array), `pos` (`DWORD` linear offset), `neighbors` (`DWORD` adjacent occupied cell count).
* **Logical & Screen Coordinates:** `row`, `col`, `rowCursor`, `colCursor` (`[0, 9]`), and `rowScreen`, `colScreen`, `rowScreenIni`, `colScreenIni`.
* **Match Control:** `player` (`1` or `2`), `tecla` (input buffer), `carac` (output buffer), `insert` (move validity flag), and `Winner` (`0`: ongoing, `1`: Player 1, `2`: Player 2, `3`: draw).

---

## Subroutine Architecture

Every exported subroutine (`public C`) encapsulates a specific stage of the game loop:

* **`showCursor`**
  * Translates logical board coordinates `(rowCursor, colCursor)` into terminal screen coordinates using `rowScreen = rowScreenIni + (rowCursor * 2)` and `colScreen = colScreenIni + (colCursor * 4)`, delegating cursor positioning to `gotoxy`.
* **`calcIndex`**
  * Computes the linear byte offset `pos = row * 10 + col` to map 2D matrix coordinates `[row][col]` onto the 1D flat memory layout `[mBoard + pos]`.
* **`showBoard`**
  * Iterates across all 100 cells (`row` `0..9`, `col` `0..9`), updates screen cursor coordinates, fetches each byte from `mBoard`, and prints the board state.
* **`moveCursor` & `moveCursorContinuous`**
  * Polls keyboard inputs (`i`: up, `k`: down, `j`: left, `l`: right, `space`: confirm, `q`: quit), filters invalid keys, enforces strict `[0, 9]` board boundary checks, and loops until placement confirmation or exit.
* **`showPlayer`**
  * Converts the integer `player` ID (`1` or `2`) into its ASCII representation (`'1'` / `'2'`) and renders the corresponding active token (`'X'` / `'O'`) on the status bar.
* **`CheckAround`**
  * Scans the 8-neighborhood (`[-1..1, -1..1]`, skipping `(0, 0)`) around the active cursor, clamps perimeter offsets to `[0, 9]` to prevent out-of-bounds reads, counts non-empty neighbors, and displays the count on screen.
* **`putPiece`**
  * Validates placement rules (target cell must be `' '` and `neighbors > 0`), writes the active player's token into `mBoard`, sets `insert = 1`, refreshes the display, and toggles turns.
* **`CheckLineHVF`**
  * Invokes `putPiece` and, upon a valid insertion, scans both horizontal and vertical vectors across the 10×10 board for **5 consecutive matching tokens** (`'X'` or `'O'`), updating `Winner` or flagging a full-board draw (`Winner = 3`).

---

## Low-Level Engineering & Optimization Highlights

* **Bitwise Arithmetic Optimization:**
  * Replaces hardware `mul` instructions with bit-shift equivalents: `row * 10` in `calcIndex` is computed as `(row << 3) + (row << 1)`, while screen scaling (`×2` and `×4`) uses `shl eax, 1` and `shl eax, 2`.
* **Stack Frame & Register Discipline:**
  * Every procedure establishes a clean stack frame (`push ebp` / `mov ebp, esp`) and restores general-purpose registers (`eax`, `ebx`, `ecx`, `edx`, `esi`, `edi`) via custom `Push_all` / `Pop_all` macros so C callers retain register integrity across nested calls.
* **Flat Memory Addressing:**
  * Uses base-plus-index addressing (`lea ebx, [mBoard]` followed by `mov al, [ebx + esi]`) for direct byte-level reads and writes.

---

## Repository Structure & Build Context

```text
x86-assembly-five-in-a-row/
├── src/
│   └── game_logic.asm    # Complete 32-bit x86 MASM game logic & C ABI bindings
└── README.md
````
---

## Author
* **Alex Cadevall** — [GitHub](https://github.com/alexcade)

*Developed as part of the Computer Structure (Estructura de Computadors) coursework in the Computer Engineering degree at Universitat Autònoma de Barcelona (UAB).*
