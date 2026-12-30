> Word Counter In Three Architectures

This repository implements a Word Counter for three different architectures

This code implements the following automaton:
```
┌───────────────────────────────────────────┐
│                                           │
│              1         1    ┌┐1           │
│        >a0 ─────> a1 ─────> a2            │
│          │       2│^        │             │
│          │   2    v│1       │2            │
│          └──────> a3 <──────┘             │
│                   └┘2                     │
│                                           │
▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀
```

1. Alphanumeric
2. Non-alphanumeric

# Requirements
## HLASM
- HLASM
- JES2 or JES3
## For x86-64
- Linux enviroment
- nasm
- ld
- make
## For RISCV-32
- Linux enviroment
- gnu as
- ld
- make

# Instructions
## HLASM
- Upload both files to your mainframe
- Edit the JCL to suit your enviroment
- Run the job
## x86-64
- Run `make`, it will assemble and link with the name **main**
- `./main <file>`
## RISCV-32
- Run `make`, it will assemble and link with the name **main**
- `./main <file>` or `qemu-riscv32 main <file>`

# License
The code is in MIT LICENSE check [LICENSE](LICENSE) for more information
