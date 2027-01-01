# Advent Of Code

Solving [Advent Of Code](https://adventofcode.com/2023/)

2022-2024 => C++

2025 => Rust

2026 => Haskell

# Haskell setup

## Cabal

```zsh
cd 2026
cabal build day02 
cabal run -O2 day04 -- day04/input
```
## Manual 

```zsh
cd 2026
cabal install --lib split containers array --package-env . --force-reinstalls
ghc -Wall -i_lib day04/Main.hs -o Main
./Main day04/input
```
# C++ setup

## Usage

Use the `makefile` in the problem subfolders.
e.g.
```bash
make #to build the project
make run #to run the program
make clean # to delete object files and the program
```

## Debug

Using `VSCode` change `.vscode/tasks.json` and `.vscode/launch.json` as per below 
```bash
{
    "type": "cppbuild",
    "label": "Build [year]/[day]/main",
    "command": "make",
    "args": ["main"],
    "options": {
        "cwd": "${cwd}/[year]/[day]"
    },
    "detail": "Build [year]/[day]/main"
}
```
```bash
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Debug [year]/[day]/main",
            "type": "lldb",
            "console": "integratedTerminal",
            "request": "launch",
            "program": "${cwd}/[year]/[day]/main",
            "args": [],
            "cwd": "${cwd}/[year]/[day]",
            "preLaunchTask": "Build [year]/[day]/main"
        }

    ]
}
```
