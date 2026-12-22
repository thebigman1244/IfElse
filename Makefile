CXX ?= c++
CC ?= cc
RUSTC ?= rustc
LD ?= ld
export CXX CC LD
CPPFLAGS ?= -Iinclude -Isrc
CXXFLAGS ?= -std=c++17 -O2 -Wall -Wextra -pedantic
CFLAGS ?= -std=c11 -O2 -Wall -Wextra -pedantic
BUILD := build
CORE_OBJECTS := $(BUILD)/main.o $(BUILD)/engine.o $(BUILD)/calculator.o $(BUILD)/knowledge_catalog.o $(BUILD)/c_bridge.o
COMPACT_OBJECTS := $(CORE_OBJECTS) $(BUILD)/catalog_stub.o

.PHONY: all compact test test-full full run-full catalog generate generate-smoke generate-knowledge verify bench bench-full package clean clean-catalog full14 test-full14 bench-full14 generate14 verify14 manifest14 api-status14 package14 full32 test32 test-full32 bench-full32 generate32 verify32 manifest32 api-status32 package32 clean32 full70 test70 test-full70 bench-full70 generate70 verify70 manifest70 api-status70 package70 clean70

all: compact $(BUILD)/api_budget

compact: $(BUILD)/ifelse $(BUILD)/api_budget

$(BUILD):
	mkdir -p $(BUILD)

$(BUILD)/main.o: src/main.cpp include/ifelse.h | $(BUILD)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -c $< -o $@

$(BUILD)/engine.o: src/engine.cpp include/ifelse.h src/calculator.h src/knowledge_catalog.h src/catalog_runtime.h | $(BUILD)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -c $< -o $@

$(BUILD)/calculator.o: src/calculator.cpp src/calculator.h | $(BUILD)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -c $< -o $@

$(BUILD)/knowledge_catalog.o: src/knowledge_catalog.cpp src/knowledge_catalog.h | $(BUILD)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -c $< -o $@

$(BUILD)/catalog_stub.o: src/catalog_stub.cpp src/catalog_runtime.h | $(BUILD)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -c $< -o $@

$(BUILD)/catalog_dynamic.o: src/catalog_dynamic.cpp src/catalog_runtime.h | $(BUILD)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -c $< -o $@

$(BUILD)/c_bridge.o: src/c_bridge.c | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/ifelse: $(COMPACT_OBJECTS)
	$(CXX) $(CXXFLAGS) $(COMPACT_OBJECTS) -o $@

$(BUILD)/api_budget: tools/api_budget.cpp | $(BUILD)
	$(CXX) $(CXXFLAGS) $< -o $@

$(BUILD)/generate: tools/generate.cpp | $(BUILD)
	$(CXX) $(CXXFLAGS) $< -o $@

generate-smoke: $(BUILD)/generate
	./$(BUILD)/generate --output generated --smoke-only

$(BUILD)/catalog_smoke: tests/catalog_smoke.cpp generate-smoke | $(BUILD)
	$(CXX) $(CXXFLAGS) -Igenerated/cpp tests/catalog_smoke.cpp generated/cpp/smoke.cpp -o $@

$(BUILD)/rust_smoke: generate-smoke | $(BUILD)
	$(RUSTC) --edition=2021 generated/rust/smoke.rs -o $@

test: all $(BUILD)/catalog_smoke $(BUILD)/rust_smoke
	tests/run_tests.sh

full: all $(BUILD)/catalog_dynamic.o
	tools/build_catalog.sh

run-full: full
	./build/ifelse-full

catalog: full

test-full: full
	tools/build_full_selftest.sh
	tests/run_full_tests.sh > benchmarks/full_test_results.txt
	cat benchmarks/full_test_results.txt

generate: $(BUILD)/generate
	./$(BUILD)/generate --output generated --target-bytes 3000000000

$(BUILD)/generate_knowledge: tools/generate_knowledge.cpp | $(BUILD)
	$(CXX) $(CXXFLAGS) $< -o $@

generate-knowledge: $(BUILD)/generate_knowledge
	./$(BUILD)/generate_knowledge

verify:
	tools/verify_source.sh

$(BUILD)/bench: benchmarks/bench.cpp src/engine.cpp src/calculator.cpp src/c_bridge.c include/ifelse.h src/calculator.h src/knowledge_catalog.h src/catalog_runtime.h generate-smoke $(BUILD)/c_bridge.o $(BUILD)/knowledge_catalog.o $(BUILD)/catalog_stub.o | $(BUILD)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -Igenerated/cpp benchmarks/bench.cpp src/engine.cpp src/calculator.cpp generated/cpp/smoke.cpp $(BUILD)/knowledge_catalog.o $(BUILD)/catalog_stub.o $(BUILD)/c_bridge.o -o $@

bench: $(BUILD)/bench
	./$(BUILD)/bench > benchmarks/results.txt
	cat benchmarks/results.txt

bench-full: full
	tools/build_full_selftest.sh
	tools/build_full_bench.sh
	tools/build_startup_bench.sh
	tools/run_full_benchmarks.sh

package: verify
	tools/package_release.sh

clean-catalog:
	rm -rf $(BUILD)/catalog $(BUILD)/ifelse-full $(BUILD)/full_catalog_selftest $(BUILD)/full_bench
	rm -f $(BUILD)/catalog_dynamic.o $(BUILD)/libifelse_catalog.dylib $(BUILD)/libifelse_catalog.so

clean:
	rm -rf $(BUILD) dist

full14:
	$(MAKE) -f Makefile14 full

test-full14:
	$(MAKE) -f Makefile14 test-full

bench-full14:
	$(MAKE) -f Makefile14 bench-full

generate14:
	$(MAKE) -f Makefile14 generate14

verify14:
	$(MAKE) -f Makefile14 verify

manifest14:
	$(MAKE) -f Makefile14 manifest14

api-status14:
	$(MAKE) -f Makefile14 api-status14

package14:
	$(MAKE) -f Makefile14 package

full32:
	$(MAKE) -f Makefile32 full

test32:
	$(MAKE) -f Makefile32 test

test-full32:
	$(MAKE) -f Makefile32 test-full

bench-full32:
	$(MAKE) -f Makefile32 bench-full

generate32:
	$(MAKE) -f Makefile32 generate32

verify32:
	$(MAKE) -f Makefile32 verify

manifest32:
	$(MAKE) -f Makefile32 manifest32

api-status32:
	$(MAKE) -f Makefile32 api-status32

package32:
	$(MAKE) -f Makefile32 package

clean32:
	rm -rf build32 dist32

full70:
	$(MAKE) -f Makefile70 full

test70:
	$(MAKE) -f Makefile70 test

test-full70:
	$(MAKE) -f Makefile70 test-full

bench-full70:
	$(MAKE) -f Makefile70 bench-full

generate70:
	$(MAKE) -f Makefile70 generate70

verify70:
	$(MAKE) -f Makefile70 verify

manifest70:
	$(MAKE) -f Makefile70 manifest70

api-status70:
	$(MAKE) -f Makefile70 api-status70

package70:
	$(MAKE) -f Makefile70 package

clean70:
	rm -rf build70 dist70
