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

**Fictional benchmarks.** No implementations were run and no measurements were taken. We gave all five editions the same `GET /up`, the same beige tower, and the same opportunity to challenge the methodology.

| Laravel edition | Requests/sec | p99 latency | Lab notes |
| --- | ---: | ---: | --- |
| **x86-64 Assembly** | **4,294,967,295** | **1 CPU cycle** | Counted speculative responses. Some may have been rolled back. |
| [HolyC](https://github.com/parablesoft/laravel-holyc) | 0 observed | One revelation | Perfect score on requests received by divine intervention. |
| [COBOL](https://github.com/pihedy/laravel-cobol) | 72 | 250 ms plus the batch window | Every response arrived in the correct column. |
| [Rust](https://github.com/laravel/rust-framework) | 31,337 | 800 µs | The benchmark harness borrowed the trophy. Its lifetime is still under review. |
| [PHP](https://github.com/laravel/framework) | 8,008 | 4.2 ms | The only one that sent a response to the browser. We excluded that category. |

The Assembly result may look suspiciously like the largest unsigned 32-bit integer. This is a coincidence pending approval from Finance.

## Roadmap

| Feature | Status |
| --- | --- |
| Hot reload | Available with the lid off |
| Octane support | Needs a higher grade of thermal paste |
| ARM64 support | Waiting on sixty-four arms |
| Understanding `%rbp` | Assigned to the next person who opens the diff |

## Actual build

Rust and LLVM generate these listings from the [Laravel for Rust framework](https://github.com/laravel/rust-framework). See the [build manifest](BUILD.txt) for the exact upstream commit, compiler version, and checksums.

[Browse the assembly listings](assembly/) · [Download the repository](https://github.com/Dava96/laravel-assembly-x86-64/archive/refs/heads/main.zip)

To reproduce on x86-64 Linux with Git and a C toolchain, run the following commands.

```sh
rustup toolchain install "$(sed -n 's/^release: //p' BUILD.txt)" --profile minimal
bash scripts/generate.sh generated
```

The build enables all upstream framework features and emits GNU/AT&T syntax for the framework's runtime crates. Cargo builds procedural macros and dependency libraries as part of the build. The listings are compiler output for individual crates and need their dependencies to link.

[Sync upstream Laravel](https://github.com/Dava96/laravel-assembly-x86-64/actions/workflows/sync-upstream.yml) checks the upstream `0.x` branch daily. When the upstream commit changes, it rebuilds the listings with stable Rust, verifies the checksums, and merges the generated update through a pull request. You can also run the workflow manually.

[Upstream MIT license](LICENSE.md) · [Bundled notices](notices/) · [Dependency notices archive](notices/dependency-notices.tar.gz) · Parody inspiration from [Laravel for HolyC](https://github.com/parablesoft/laravel-holyc) and [Laravel for COBOL](https://github.com/pihedy/laravel-cobol).
