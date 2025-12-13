# OZDOS/128

OZDOS/128 is a disk operating system for the [Ozpex 128](https://github.com/BeauConstrictor/Ozpex-128) computer architecture.

The name stands for:

> OZpex Operating System for ozpex 128

This is an operating system whose kernel exclusively executes Forth source files, which means programs are JIT compiled, so the machine code can be specifically optimised for the host computer's hardware configuration.

## Boot Process

At boot time, the BIOS hands over control to the bootloader, which uses a limited assembly-based filesystem implementation to load a file called `kernel.sys` and run it.

The `kernel.sys` file is the only machine code program in this OS, as it is the program that compiles and interprets Forth code and parses the filesystem. Once the interpreter is initialised and ready, it will load `shell.sys` (*.sys files are used as they are hidden by default). The kernel will parse the file word by word, and once it encounters a word outside of a definition, it will execute it, starting the shell - the shell acts like a REPL, allowing you to enter a line of Forth code and have it executed.

## Filesystem

The file system is known as FS/128, the successor of OZDOS-FS, used in Ozpex DOS (an OS for the Ozpex 64). This file system supports drives 8× larger, at 64KiB.

See filesystem.md for technical details.
