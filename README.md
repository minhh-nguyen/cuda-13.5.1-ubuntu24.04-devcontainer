# CUDA dev container

This repository stores the devcontainer configuration for setting up a CUDA development environment on a local machine.

## Purpose

- Provides CUDA headers/APIs to the IDE (clangd) to **hide all CUDA-related errors and warnings** while coding.
- Keeps code formatting (`.clang-format`) and clangd configuration (`.clangd`) consistent across machines.
- **Does not replace real CUDA.** This container is not meant for building or running CUDA programs — the actual work still needs to be done on the cluster.

## Contents

| File                                  | Description                                                                                                                                                                                     |
| ------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `.devcontainer/Dockerfile`            | `nvidia/cuda:13.5.1-cudnn-devel-ubuntu24.04` image (linux/amd64) with `cmake`, `ninja`, `g++`, `gdb`, `clang-tidy`, and `clangd-19` (clangd 14 on Ubuntu 22.04 cannot read newer CUDA headers). |
| `.devcontainer/devcontainer.json`     | Devcontainer config: mounts the workspace at `/workspace`, runs `git-config.sh` and `cmake` with `CMAKE_EXPORT_COMPILE_COMMANDS=ON` so clangd has a `compile_commands.json`.                    |
| `.devcontainer/git-config.sh.example` | Template for setting `user.name` / `user.email` inside the container.                                                                                                                           |
| `.devcontainer/git-config.sh`         | Local copy of the template for your personal identity. Gitignored — never committed.                                                                                                            |
| `.clangd`                             | Enables CUDA host-only mode for `.cu`, `.hpp`, `.cuh` and points to `/usr/local/cuda`.                                                                                                          |
| `.clang-format`                       | Code formatting rules (LLVM-based, 4-space indentation).                                                                                                                                        |

## Requirements

- [Docker](https://docs.docker.com/get-docker/) (with linux/amd64 image support, including on Apple Silicon).
- [Visual Studio Code](https://code.visualstudio.com/) + the [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) extension.

## Usage

1. Open the .devcontainer in your IDE (using Command Palette in VSCode or Zed IDE)
2. The first run builds the image, then automatically sets the Git identity (`git-config.sh`) and runs `cmake` to generate `build/compile_commands.json`.
3. Open your CUDA project in `/workspace` (or mount it there) and code as usual. The IDE will no longer report missing CUDA APIs or header warnings.

## Notes

- The container is only for **IntelliSense / language server** support; it does not include a GPU runtime.
- When you need to compile, test, or benchmark, do it on the cluster with real CUDA.
- `.devcontainer/git-config.sh` is listed in `.gitignore`, so your personal identity never ends up in the repo. The tracked template lives in `.devcontainer/git-config.sh.example`. On a fresh clone, create your local copy and fill in your real values:

  ```bash
  cp .devcontainer/git-config.sh.example .devcontainer/git-config.sh
  $EDITOR .devcontainer/git-config.sh
  ```

  Container creation copies the example automatically if `.devcontainer/git-config.sh` does not exist yet.

- If your project does not use CMake, you can remove the `cmake` part of `postCreateCommand` in `devcontainer.json` and provide `compile_commands.json` (or `compile_flags.txt`) for clangd yourself.

## License

This project is licensed under the [MIT](LICENSE) license.
