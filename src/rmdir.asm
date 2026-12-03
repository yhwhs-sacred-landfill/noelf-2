; rmdir.asm
BITS 64

%define stdin           0
%define stdout          1
%define stderr          2

%define sys_write       1
%define sys_exit        60
%define sys_rmdir       84

section .text
global _start

_start:
    mov rax, sys_rmdir        	; sys_rmdir system call number for Linux x86_64
    lea rdi, [rel dirname]    	; first argument: pointer to the directory path
    mov rsi, 0o755            	; second argument: directory permissions (no way we need this...)
    syscall                   	; perform the system call

    mov     rdx, message_len    ; write string length
    lea     rsi, [rel message]  ; where to start writing
    mov     rdi, stdout         ; file descriptor
    mov     rax, sys_write      ; sys_write kernel opcode in x86_64
    syscall

    mov rax, sys_exit         	; sys_exit system call number
    xor rdi, rdi              	; Exit code 0
    syscall                   	; Exit the program

section .data

; no idea how to pass command line arguments to
; raw non-elf x86 machine code with a custom loader
; yet. guess we'll just have to figure that one
; out as we go.
dirname:    db "boop", 0x00

message:    db "removed directory", 0x0A, 0x00
message_len equ $-message

