/* Host-built ARM EABI diagnostic init. No device I/O or installation. */
static long syscall3(long number, long a, long b, long c)
{
    register long r0 __asm__("r0") = a;
    register long r1 __asm__("r1") = b;
    register long r2 __asm__("r2") = c;
    register long r7 __asm__("r7") = number;
    __asm__ volatile("svc 0" : "+r"(r0) : "r"(r1), "r"(r2), "r"(r7) : "memory", "cc");
    return r0;
}

__attribute__((noreturn)) void _start(void)
{
    static const char message[] = "Project Lazarus: ARMv7 initramfs diagnostic started\n";
    syscall3(4, 1, (long)message, sizeof(message) - 1); /* write */
    for (;;) syscall3(29, 0, 0, 0); /* pause */
}
