# x86 Assembly 5-in-a-Row Game Engine

Low-level implementation of the core game logic for a 10×10 **5-in-a-Row (Gomoku)** board game written in **32-bit x86 Assembly (MASM syntax)** and designed to interoperate with a **C** host application via the `cdecl` calling convention.

## Architecture & C Interoperability

The project separates high-level console I/O from low-level board state management and algorithmic checks:

* **External C Dependencies (`PROTO C` / `extern C`):** Consumes `printChar_C`, `gotoxy_C`, and `getch_C` for terminal rendering and keyboard input, sharing global state variables (`mBoard`, `rowCursor`, `colCursor`, `player`, `Winner`, `insert`).
* **Exported Assembly Subroutines (`public C`):**
  * `showCursor` & `showPlayer`: Translates logical board coordinates `(0–9)` into terminal screen coordinates using bitwise shift operations (`shl`) and renders active player/token indicators.
  * `calcIndex`: Computes linear memory offsets (`row * 10 + col`) to access the 2D byte matrix `mBoard` in flat memory without hardware multiplication.
  * `showBoard`: Iterates over the 10×10 board state in memory and renders each cell to the screen.
  * `moveCursor` & `moveCursorContinuous`: Handles real-time keyboard polling (`i`, `j`, `k`, `l`, `space`, `q`) with strict boundary checking (`[0, 9]`).
  * `CheckAround`: Scans the 8-neighborhood around the cursor to count occupied adjacent cells while preventing out-of-bounds memory reads at board edges.
  * `putPiece`: Validates placement rules (empty cell + at least one occupied neighbor), updates `mBoard`, and switches turns.
  * `CheckLineHVF`: Scans horizontal and vertical vectors for 5 consecutive tokens and detects full-board draw conditions (`Winner = 3`).

## Technical Highlights

* **Stack Frame & Register Management:** Explicit prologue/epilogue (`push ebp` / `mov ebp, esp`) and register preservation (`Push_all` / `Pop_all` macros) to comply with C calling conventions across nested calls.
* **Bitwise Arithmetic Optimization:** Replaces costly `mul` instructions with bit shifts (`shl eax, 3` + `shl ebx, 1` for `×10` indexing; `shl` by 1 and 2 for screen coordinate scaling).
* **Direct Memory Addressing:** Uses base-plus-index addressing (`[ebx + esi]`) over flat byte arrays.

## Build Context

Originally developed and tested with **Microsoft Macro Assembler (MASM)** targeting x86 32-bit flat memory model (`.586`, `.MODEL FLAT, C`) linked against a C driver module.
