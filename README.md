# Laravel for x86-64 Assembly

**The framework for ambitious registers.**

![Retro Laravel for x86-64 Assembly parody ad with a CRT showing a mock health check](poster.png)

**Move fast. Preserve `rbx`.**

[About](#about) · [How it works](#how-it-works) · [Artisasm](#artisasm) · [Performance](#performance) · [Roadmap](#roadmap) · [Actual build](#actual-build)

> [!NOTE]
> This is an unofficial parody. The features, CLI, and benchmarks below are fictional. The assembly is real.

## About

Web frameworks have spent decades hiding the CPU from developers. We asked what would happen if we put it back in the service container. Laravel for x86-64 Assembly brings routing, persistence, and horizontal scaling to a language with sixteen general-purpose registers. One of them is technically available.

## How it works

The front controller loads each request into registers and jumps directly to the route. On a cache hit, the branch predictor has already drafted a response while PHP is still deciding which file to include.

| Laravel feature | Assembly edition |
| --- | --- |
| Routing | `GET` gets a conditional jump. `POST` gets a meeting about ownership of `rax`. |
| Eloquent | Models hydrate into registers. Eager loading requires a second socket on the motherboard. |
| Blade | Templates compile to `.rodata`. Product can change the hero copy during the next maintenance window. |
| Queues | Workers `push` jobs onto the stack and `pop` the newest one. Old jobs gain seniority. |
| Migrations | The schema lives in a register map. Renaming a column requires an ABI review. |

### A taste of routing

Our fictional calling convention puts the response status in `%eax`. Here’s the entire `/up` controller, with error handling delegated to the power supply.

```asm
health_check:
    movl $200, %eax
    ret
```

## Artisasm

The imaginary CLI asks all the familiar questions, including which registers you’re willing to give up.

```console
$ ./artisasm route:list
GET  /up  health_check  [predicted taken]

$ ./artisasm make:controller UserController
Created UserController.s (2 instructions, 380 lines of calling convention)

$ ./artisasm queue:work --once
Popped the newest job. The oldest job has been promoted.
```

## Performance

These numbers came from a spreadsheet with the formulas disabled.

| Metric | Laravel for x86-64 Assembly |
| --- | ---: |
| p99 latency | 1 branch, with the wind behind it |
| Requests per second | All of them, speculatively |
| Memory footprint | 16 registers and a modest heap we’re counting separately |
| Cold start | BIOS permitting |

## Roadmap

| Feature | Status |
| --- | --- |
| Hot reload | Available with the lid off |
| Octane support | Needs a higher grade of thermal paste |
| ARM64 support | Waiting on sixty-four arms |
| Understanding `%rbp` | Assigned to the next person who opens the diff |

## Actual build

Rust and LLVM generate these listings from the [Laravel for Rust framework](https://github.com/laravel/rust-framework) at upstream commit [`20df5f7`](https://github.com/laravel/rust-framework/commit/20df5f7f96c9ee43983e887d1261363924e1ddec).

To reproduce on x86-64 Linux with Git and a C toolchain, run the following commands.

```sh
rustup toolchain install 1.100.1 --profile minimal
bash scripts/generate.sh generated
```

The build enables all upstream framework features and emits GNU/AT&T syntax for the framework's runtime crates. Cargo builds procedural macros and dependency libraries as part of the build. The listings are compiler output for individual crates and need their dependencies to link.

[Upstream MIT license](LICENSE.md) · [Bundled notices](notices/) · Parody inspiration from [Laravel for HolyC](https://github.com/parablesoft/laravel-holyc) and [Laravel for COBOL](https://github.com/pihedy/laravel-cobol).
