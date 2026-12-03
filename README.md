# x86 File Allocation Simulator

Computer architecture coursework that simulates allocating, locating, deleting, and defragmenting files. [Part 1](src/part1.s) uses a one-dimensional layout and [Part 2](src/part2.s) uses a two-dimensional layout. The [src/](src/) directory also contains C++ implementations and the stress-test generator.

## Build and test

Use an x86 Linux environment with GCC and 32-bit development libraries. On Debian or Ubuntu, install `gcc-multilib` and `g++-multilib`. On other architectures, use an x86 Linux VM or container.

```sh
mkdir -p build
gcc -m32 -no-pie src/part1.s -o build/part1
gcc -m32 -no-pie src/part2.s -o build/part2
./build/part2 < tests/fixtures/1.in
bash test_asm.sh part2.s
```

[tests/fixtures/](tests/fixtures/) contains numbered tests and expected output for Part 2. Run an individual fixture with `bash test_asm.sh part2.s 1`. Append `--stress` to compare random cases against the C++ reference until a difference appears or you stop the run with Ctrl+C. See [tests/examples/](tests/examples/) for additional example inputs.

## Example

Part 2 reads a command count followed by the commands. This example adds descriptor `7` with size `16`, then looks up descriptor `7`. The two lines show the allocated range and the lookup result.

```sh
./build/part2 <<'EOF'
2
1
1
7 16
2
7
EOF
```

```text
7: ((0, 0), (0, 1))
((0, 0), (0, 1))
```
