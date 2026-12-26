# CUDA dev container

This repository stores the devcontainer configuration for setting up a CUDA development environment on a local machine.

## Purpose

- Provides CUDA headers/APIs to the IDE (clangd) to **hide all CUDA-related errors and warnings** while coding.
- Keeps code formatting (`.clang-format`) and clangd configuration (`.clangd`) consistent across machines.
- **Runs CUDA exercises on the CPU** with [cuda4cpu](https://github.com/javier-cabezas/cuda4cpu), so small programs can be run and debugged without an NVIDIA GPU.
- **Does not replace a real GPU.** Performance, and the final check of an assignment, still belong on the cluster.

## Running CUDA on the CPU

Inside the container:

```bash
bash examples/run.sh
```

For a single file:

```bash
cuda4cpu-nvcc -O2 examples/01-vector-add.cu -o /tmp/vector-add && /tmp/vector-add
```

`cuda4cpu-check` looks for bugs a GPU can hide, such as a missing `__syncthreads()`. The example below is wrong on purpose, so the command reports it and exits with code 1:

```bash
cuda4cpu-check examples/bugs/missing-barrier.cu
```

| Command         | What it does                               |
| --------------- | ------------------------------------------ |
| `cuda4cpu-nvcc` | Builds a program that runs on the CPU      |
| `nvcc`          | NVIDIA's compiler; the program needs a GPU |

### Limitations

- Timings say nothing about GPU performance.
- cuda4cpu is a small third-party project that implements part of the CUDA API. A program that works here can still fail on a GPU.
- Only the three programs and the bug example in `examples/` have been tried, on Apple Silicon (ARM64).
- cuda4cpu's authors test on x86-64. On ARM64 it uses a portable fallback for thread switching.

## Contents

| File                                  | Description                                                                                                                                                                                                                                                |
| ------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `.devcontainer/Dockerfile`            | `nvidia/cuda:13.5.1-base-ubuntu24.04` with `nvcc`, the CUDA runtime headers, `g++`, `cmake`, `ninja`, `git`, `ssh`, `gdb` and `clangd-19`; builds cuda4cpu v0.7.0 from source into `/opt/cuda4cpu`; copies the clangd stub headers to `/opt/clangd-stubs`. |
| `.devcontainer/devcontainer.json`     | Names the container `cuda-container`, mounts the project at `/cuda-container` and runs `configure.sh` after creation.                                                                                                                                      |
| `examples/`                           | Three CUDA programs, `run.sh` to run them, and one intentional bug in `examples/bugs/`.                                                                                                                                                                    |
| `.devcontainer/configure.sh`          | Sets the Git identity, then runs `cmake` on `src/` or the root (skipped without `CMakeLists.txt`) to create `compile_commands.json`.                                                                                                                       |
| `.devcontainer/git-config.sh.example` | Template for setting `user.name` / `user.email` inside the container.                                                                                                                                                                                      |
| `.devcontainer/git-config.sh`         | Local copy of the template for your personal identity. Gitignored — never committed.                                                                                                                                                                       |
| `.clangd`                             | Enables CUDA host-only mode for `.cu`, `.hpp`, `.cuh` and points to `/usr/local/cuda`.                                                                                                                                                                     |
| `.clang-format`                       | Code formatting rules (LLVM-based, 4-space indentation).                                                                                                                                                                                                   |

## Requirements

- [Docker](https://docs.docker.com/get-docker/) (x86_64 and ARM, including Apple Silicon).
- [Visual Studio Code](https://code.visualstudio.com/) + the [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) extension.

## Usage

1. Open the .devcontainer in your IDE (using Command Palette in VSCode or Zed IDE)
2. The first run builds the image, then `configure.sh` sets the Git identity and runs `cmake`, which writes `compile_commands.json` to `src/build/` (or `build/`).
3. Open your CUDA project in `/cuda-container` (or mount it there) and code as usual. The IDE will no longer report missing CUDA APIs or header warnings.

## Notes

- The container has no GPU runtime: programs built with `nvcc` cannot run here.
- Benchmark, and verify final results, on the cluster with real CUDA.
- The container name is fixed, so only one `cuda-container` container can exist at a time. Remove the old one with `docker rm -f cuda-container` before creating it from another folder.
- `.devcontainer/git-config.sh` is listed in `.gitignore`, so your personal identity never ends up in the repo. The tracked template lives in `.devcontainer/git-config.sh.example`. On a fresh clone, create your local copy and fill in your real values:

  ```bash
  cp .devcontainer/git-config.sh.example .devcontainer/git-config.sh
  $EDITOR .devcontainer/git-config.sh
  ```

  Container creation copies the example automatically if `.devcontainer/git-config.sh` does not exist yet.

- If your project does not use CMake, `configure.sh` skips `cmake`; provide `compile_commands.json` (or `compile_flags.txt`) for clangd yourself.

## License

This project is licensed under the [MIT](LICENSE) license.
