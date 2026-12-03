section .text
global _start

%define stdout          1

%define sys_write       1
%define sys_open        2
%define sys_close       3
%define sys_lseek       8
%define sys_mmap        9
%define sys_munmap      11
%define sys_exit        60

_start:
    ; load argc and argv addresses
    mov rdi, [rsp]           ; rdi = argc
    lea rsi, [rsp + 8]       ; rsi = argv

    ; check argc (at least 2)
    cmp rdi, 2
    jl  print_usage_and_exit

    ; Load argv[1] to filename
    mov rdx, [rsi + 8]      ; argv[1]
    mov [filename], rdx

    ; open(filename, O_RDONLY)
    mov rax, sys_open
    mov rdi, [filename]
    xor rsi, rsi            ; O_RDONLY
    syscall
    mov [fd], eax

    ; lseek(fd, 0, SEEK_END)
    mov rax, sys_lseek
    mov rdi, [fd]
    xor rsi, rsi            ; offset = 0
    mov rdx, 2              ; SEEK_END
    syscall
    mov [size], rax

    ; Reset offset to start of file
    mov rax, sys_lseek
    mov rdi, [fd]
    xor rsi, rsi            ; offset = 0
    xor rdx, rdx            ; SEEK_SET
    syscall

    ; mmap(NULL, size, PROT_READ | PROT_WRITE | PROT_EXEC, MAP_PRIVATE, fd, 0)
    mov rax, sys_mmap
    xor rdi, rdi            ; NULL
    mov rsi, [size]         ; size
    mov rdx, 7              ; PROT_READ | PROT_WRITE | PROT_EXEC
    mov r10, 2              ; MAP_PRIVATE
    mov r8, [fd]            ; fd
    xor r9, r9              ; offset = 0
    syscall
    mov [bin], rax
    cmp rax, -1             ; MAP_FAILED
    je  mmap_failed

    ; Close the file descriptor
    mov rax, 3              ; sys_close
    mov rdi, [fd]
    syscall

    ; Call the loaded binary
    mov rax, [bin]
    call rax

    ; munmap(bin, size)
    mov rax, sys_munmap
    mov rdi, [bin]          ; bin
    mov rsi, [size]         ; size
    syscall

    ; Exit
    mov rax, sys_exit
    xor rdi, rdi            ; status 0
    syscall

print_usage_and_exit:
    mov rax, sys_write
    mov rdi, stdout
    mov rsi, usage_msg          ; what to print
    mov rdx, usage_msg.len      ; length of the message
    syscall
    mov rax, sys_exit
    mov rdi, 1                  ; status 1
    syscall

mmap_failed:
    mov rax, sys_write
    mov rdi, stdout
    mov rsi, mmap_fail_msg      ; what to print
    mov rdx, mmap_fail_msg.len  ; length of the message
    syscall
    mov rax, sys_exit
    mov rdi, 1                  ; status 1
    syscall

section .data
    usage_msg db "usage: ld <raw-binary>", 0xa, 0
    usage_msg.len equ $ - usage_msg

    mmap_fail_msg db "Failed to mmap", 0xa, 0
    mmap_fail_msg.len equ $ - mmap_fail_msg

section .bss
    filename resq 1
    fd resd 1
    size resq 1
    bin resq 1
