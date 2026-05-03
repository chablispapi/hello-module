# hello-module

A minimal out-of-tree Linux kernel module. Prints a message to the kernel log on load and unload.

This is the smallest possible kernel module — its purpose isn't to do anything useful, but to exercise the full build, load, and unload workflow used for any kernel-side code. I built it as a starting point for learning kernel development, after building a mainline Linux kernel from source and booting it in QEMU.

## What it does

On `insmod`, the module's init function runs and writes `hello: module loaded` to the kernel log via `pr_info`. On `rmmod`, the exit function writes `hello: module unloaded`. Both messages are visible via `dmesg` or directly on the console if it's redirected to the kernel log.

## Building

The module must be compiled against the same kernel it will be loaded into. You'll need:

- A kernel source tree that has been fully configured and built (specifically, it must contain a populated `Module.symvers` — produce this by running `make modules` in the kernel source tree).
- The same toolchain used to build that kernel.

Edit the `KDIR` variable in the `Makefile` to point at your kernel source tree, then:

```sh
make
```

This produces `hello.ko`, a relocatable ELF object the kernel can load.

## Loading and unloading

On the target system (a QEMU VM in my case, but any Linux system running the matching kernel works):

```sh
insmod hello.ko
dmesg | tail -1        # should show: hello: module loaded
lsmod | grep hello     # confirm it's listed
rmmod hello
dmesg | tail -1        # should show: hello: module unloaded
```

## Environment used

- Host: Apple M1 MacBook Air running macOS, with Lima providing an Ubuntu ARM64 VM.
- Kernel: Linux 7.0.3 mainline, built for ARM64 with `defconfig` plus `make modules`.
- Target: QEMU `aarch64` `virt` machine with a BusyBox-based initramfs.
- Toolchain: GCC on Ubuntu 24.04 inside the VM.

## Notes on what the code does

- `MODULE_LICENSE("GPL")` is required for the kernel to grant access to GPL-only symbols (which includes most of the useful kernel API). Without it, the kernel taints itself on load.
- `__init` and `__exit` are section attributes that let the kernel free the init code's memory after the module is loaded.
- `pr_info` is the kernel-side equivalent of `printf` for informational messages — it writes to the kernel ring buffer at `KERN_INFO` priority.
- `module_init` and `module_exit` register the entry and exit functions; the function names themselves are arbitrary.

## Next steps

Planned extensions to this module as I keep learning:

- Convert it into a misc character device that registers `/dev/hello` and supports `read`/`write` from userspace.
- Add a sysfs attribute for runtime configuration.
- Eventually, port it to Rust using the Rust-for-Linux infrastructure.

## License

GPL-2.0, matching the kernel.
