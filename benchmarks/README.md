# Benchmarks

Run `make bench` to rebuild the compact benchmark and replace `results.txt` with fresh measurements.

Run `make bench-full` to build the complete catalog library and launcher, then measure:

- Launcher startup using high-resolution fork/exec timing.
- First catalog loading through a fresh launcher process.
- Warm chatbot response speed and direct generated-catalog throughput.
- Peak RSS for the benchmark and the all-module self-test.
- Launcher and catalog-library byte sizes.
- Known-answer accuracy and exact chatbot/catalog agreement.

Full results are written to `full_results.txt`; the complete test log is `full_test_results.txt`. These measurements cover the dynamic launcher and complete catalog library, not a monolithic executable. Timings depend on the host, compiler, operating-system page cache, and system load.

The checked-in results are real output from the 2026-12-21 verification runs. They are retained as evidence rather than filled with estimated numbers.
