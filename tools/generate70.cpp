#include <algorithm>
#include <cctype>
#include <cstdint>
#include <cstdio>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <utility>
#include <vector>

namespace fs = std::filesystem;

namespace {

std::string module_name(std::uint64_t index)
{
    char buffer[64];
    std::snprintf(buffer, sizeof(buffer), "module_%05llu", static_cast<unsigned long long>(index));
    return buffer;
}

class Generator {
public:
    Generator(fs::path output, std::uint64_t target, unsigned rules, unsigned branches, unsigned operations,
              std::uint64_t seed = 0, unsigned shards = 1, std::string symbol_prefix = "ifelse14")
        : output_(std::move(output)), target_(target), rules_per_module_(rules), branches_(branches), operations_(operations),
          seed_(seed), shards_(shards), symbol_prefix_(std::move(symbol_prefix))
    {
        if (target == 0 || rules == 0 || branches < 2 || operations == 0 || shards == 0) {
            throw std::runtime_error("invalid generator parameters");
        }
    }

    void smoke_only()
    {
        write_smoke();
        std::cout << "smoke_generated=true\n";
    }

    void generate()
    {
        fs::create_directories(output_ / "cpp");
        fs::create_directories(output_ / "rust");
        write_smoke();
        remove_old_modules();

        std::uint64_t module_bytes = 0;
        std::uint64_t module_count = 0;
        if (shards_ > 1000000) {
            throw std::runtime_error("shard limit exceeded");
        }
        while (module_bytes < target_) {
            std::string source = function_source(module_name(module_count), rules_per_module_, branches_, operations_);
            write_file(output_ / "cpp" / (module_name(module_count) + ".cpp"), source);
            module_bytes += source.size();
            ++module_count;
            if (module_count > 1000000) {
                throw std::runtime_error("module limit exceeded");
            }
        }
        if (shards_ > module_count) {
            throw std::runtime_error("shard count exceeds module count");
        }
        write_catalog(module_count);
        std::cout << "generated_modules=" << module_count << '\n'
                  << "module_bytes=" << module_bytes << '\n'
                  << "target_bytes=" << target_ << '\n'
                  << "rules_per_module=" << rules_per_module_ << '\n'
                  << "seed=" << seed_ << '\n'
                  << "shards=" << shards_ << '\n'
                  << "constants_issued=" << serial_ << '\n';
    }

private:
    fs::path output_;
    std::uint64_t target_;
    unsigned rules_per_module_;
    unsigned branches_;
    unsigned operations_;
    std::uint64_t seed_;
    unsigned shards_;
    std::string symbol_prefix_;
    std::uint64_t serial_ = 0;

    std::uint64_t constant()
    {
        if (serial_ == UINT64_MAX) {
            throw std::runtime_error("constant serial space exhausted");
        }
        std::uint64_t value = serial_ + 0x9e3779b97f4a7c15ULL + seed_;
        value = (value ^ (value >> 30)) * 0xbf58476d1ce4e5b9ULL;
        value = (value ^ (value >> 27)) * 0x94d049bb133111ebULL;
        ++serial_;
        return value ^ (value >> 31);
    }

    std::uint64_t nonzero_constant()
    {
        std::uint64_t value = constant();
        if (value == 0) {
            value = 1;
        }
        return value;
    }

    void append_hex(std::string& output, std::uint64_t value, bool c_suffix)
    {
        static const char digits[] = "0123456789abcdef";
        output += "0x";
        for (int shift = 60; shift >= 0; shift -= 4) {
            output += digits[(value >> shift) & 0xfULL];
        }
        if (c_suffix) {
            output += "ULL";
        }
    }

    void append_constant(std::string& output)
    {
        append_hex(output, constant(), true);
    }

    void append_rust_constant(std::string& output, std::uint64_t value)
    {
        append_hex(output, value, false);
    }

    void append_operations(std::string& output, unsigned branch)
    {
        for (unsigned operation = 0; operation < operations_; ++operation) {
            output += "s=";
            if ((branch + operation) % 2 == 0) {
                output += "(s^";
            } else {
                output += "(s*";
            }
            append_constant(output);
            output += ")+";
            append_constant(output);
            output += ";";
        }
    }

    void append_rule(std::string& output)
    {
        output += "s=s^";
        append_constant(output);
        output += ";";
        for (unsigned branch = 0; branch < branches_; ++branch) {
            if (branch == 0) {
                output += "if";
            } else if (branch + 1 < branches_) {
                output += "else if";
            } else {
                output += "else";
            }
            if (branch + 1 < branches_) {
                output += "((x+";
                append_constant(output);
                output += ")%";
                append_hex(output, nonzero_constant(), true);
                output += "==";
                append_constant(output);
                output += "){";
            } else {
                output += "{";
            }
            append_operations(output, branch);
            output += "}";
        }
        output += "\n";
    }

    std::string function_source(const std::string& name, unsigned rules, unsigned branches, unsigned operations)
    {
        unsigned saved_branches = branches_;
        unsigned saved_operations = operations_;
        branches_ = branches;
        operations_ = operations;
        std::string source = "unsigned long long ifelse_" + name + "(unsigned long long x){unsigned long long s=x^";
        append_constant(source);
        source += ";";
        source.reserve(static_cast<std::size_t>(rules) * 900 + 128);
        for (unsigned rule = 0; rule < rules; ++rule) {
            append_rule(source);
        }
        source += "return s^";
        append_constant(source);
        source += ";}\n";
        branches_ = saved_branches;
        operations_ = saved_operations;
        return source;
    }

    void write_smoke()
    {
        fs::create_directories(output_ / "cpp");
        fs::create_directories(output_ / "rust");
        std::string cpp = function_source("smoke", 8, 4, 2);
        write_file(output_ / "cpp" / "smoke.cpp", cpp);
        write_file(output_ / "cpp" / "smoke.h",
                   "#ifndef IFELSE_SMOKE_H\n#define IFELSE_SMOKE_H\n"
                   "unsigned long long ifelse_smoke(unsigned long long x);\n#endif\n");

        std::string rust = "fn ifelse_smoke(x: u64) -> u64 {\nlet mut s = x ^ ";
        append_rust_constant(rust, constant());
        rust += "u64;\n";
        for (unsigned rule = 0; rule < 8; ++rule) {
            rust += "s ^= ";
            append_rust_constant(rust, constant());
            rust += "u64;\n";
            for (unsigned branch = 0; branch < 4; ++branch) {
                if (branch == 0) {
                    rust += "if ";
                } else if (branch + 1 < 4) {
                    rust += "else if ";
                } else {
                    rust += "else ";
                }
                if (branch + 1 < 4) {
                    rust += "(x.wrapping_add(";
                    append_rust_constant(rust, constant());
                    rust += "u64)) % ";
                    append_rust_constant(rust, nonzero_constant());
                    rust += "u64 == ";
                    append_rust_constant(rust, constant());
                    rust += "u64 ";
                }
                rust += "{\n";
                for (unsigned operation = 0; operation < 2; ++operation) {
                    if ((branch + operation) % 2 == 0) {
                        rust += "s = (s ^ ";
                        append_rust_constant(rust, constant());
                        rust += "u64).wrapping_add(";
                    } else {
                        rust += "s = s.wrapping_mul(";
                        append_rust_constant(rust, constant());
                        rust += "u64).wrapping_add(";
                    }
                    append_rust_constant(rust, constant());
                    rust += "u64);\n";
                }
                rust += "}\n";
            }
        }
        rust += "s\n}\nfn main() {\nprintln!(\"{}\", ifelse_smoke(42));\n}\n";
        write_file(output_ / "rust" / "smoke.rs", rust);
    }

    void remove_old_modules()
    {
        for (const auto& entry : fs::directory_iterator(output_ / "cpp")) {
            std::string filename = entry.path().filename().string();
            if ((filename.rfind("module_", 0) == 0 || filename.rfind("shard_", 0) == 0) &&
                entry.path().extension() == ".cpp") {
                fs::remove(entry.path());
            }
        }
        fs::remove(output_ / "cpp" / "catalog.cpp");
        fs::remove(output_ / "cpp" / "catalog.h");
        fs::remove(output_ / "cpp" / "shards.h");
        fs::remove(output_ / "cpp" / "shards.txt");
    }

    void write_catalog(std::uint64_t module_count)
    {
        if (shards_ > 1) {
            write_sharded_catalog(module_count);
            return;
        }
        std::string header = "#ifndef IFELSE_CATALOG_H\n#define IFELSE_CATALOG_H\n";
        std::string source = "#include \"catalog.h\"\ntypedef unsigned long long (*IfElseCatalogFunction)(unsigned long long);\nstatic IfElseCatalogFunction const functions[] = {\n";
        for (std::uint64_t index = 0; index < module_count; ++index) {
            std::string name = module_name(index);
            header += "unsigned long long ifelse_" + name + "(unsigned long long);\n";
            source += "ifelse_" + name + ",\n";
        }
        header += "extern \"C\" {\nunsigned long long ifelse_catalog(unsigned int module,unsigned long long x);\nunsigned int ifelse_catalog_module_count();\n}\n#endif\n";
        source += "};\nunsigned long long ifelse_catalog(unsigned int module,unsigned long long x){\n";
        source += "if(module>=sizeof(functions)/sizeof(functions[0])){return 0;}else{return functions[module](x);}}\n";
        source += "unsigned int ifelse_catalog_module_count(){return " + std::to_string(module_count) + "U;}\n";
        write_file(output_ / "cpp" / "catalog.h", header);
        write_file(output_ / "cpp" / "catalog.cpp", source);
    }

    static std::string shard_tag(unsigned int shard)
    {
        char buffer[64];
        std::snprintf(buffer, sizeof(buffer), "%02u", shard);
        return buffer;
    }

    void write_sharded_catalog(std::uint64_t module_count)
    {
        std::vector<std::uint64_t> offsets(shards_ + 1, 0);
        for (unsigned int shard = 0; shard < shards_; ++shard) {
            offsets[shard + 1] = offsets[shard] + module_count / shards_ +
                                 (shard < module_count % shards_ ? 1 : 0);
        }

        std::string header = "#ifndef IFELSE_CATALOG_H\n#define IFELSE_CATALOG_H\n";
        for (std::uint64_t index = 0; index < module_count; ++index) {
            header += "unsigned long long ifelse_" + module_name(index) + "(unsigned long long);\n";
        }
        header += "extern \"C\" {\n";
        for (unsigned int shard = 0; shard < shards_; ++shard) {
            const std::string tag = shard_tag(shard);
            header += "unsigned long long " + symbol_prefix_ + "_shard_" + tag + "(unsigned int module,unsigned long long x);\n";
            header += "unsigned int " + symbol_prefix_ + "_shard_" + tag + "_count();\n";
        }
        header += "}\n#endif\n";

        std::string upper_prefix = symbol_prefix_;
        std::transform(upper_prefix.begin(), upper_prefix.end(), upper_prefix.begin(), [](unsigned char character) {
            return static_cast<char>(std::toupper(character));
        });
        std::string manifest = "#ifndef " + upper_prefix + "_SHARDS_H\n#define " + upper_prefix + "_SHARDS_H\n";
        manifest += "static const unsigned int " + symbol_prefix_ + "_shard_count = " + std::to_string(shards_) + "U;\n";
        manifest += "static const unsigned int " + symbol_prefix_ + "_module_count = " + std::to_string(module_count) + "U;\n";
        manifest += "static const unsigned int " + symbol_prefix_ + "_shard_offsets[] = {";
        for (unsigned int shard = 0; shard <= shards_; ++shard) {
            manifest += (shard == 0 ? "" : ",") + std::to_string(offsets[shard]) + "U";
        }
        manifest += "};\nstatic const unsigned int " + symbol_prefix_ + "_shard_counts[] = {";
        for (unsigned int shard = 0; shard < shards_; ++shard) {
            manifest += (shard == 0 ? "" : ",") + std::to_string(offsets[shard + 1] - offsets[shard]) + "U";
        }
        manifest += "};\n#endif\n";

        std::string shard_list;
        for (unsigned int shard = 0; shard < shards_; ++shard) {
            const std::string tag = shard_tag(shard);
            shard_list += tag + " " + std::to_string(offsets[shard]) + " " +
                          std::to_string(offsets[shard + 1] - offsets[shard]) + "\n";
            std::string source = "#include \"catalog.h\"\ntypedef unsigned long long (*IfElseShardFunction)(unsigned long long);\nstatic IfElseShardFunction const functions[] = {\n";
            for (std::uint64_t index = offsets[shard]; index < offsets[shard + 1]; ++index) {
                source += "ifelse_" + module_name(index) + ",\n";
            }
            source += "};\n";
            source += "extern \"C\" unsigned long long " + symbol_prefix_ + "_shard_" + tag + "(unsigned int module,unsigned long long x){\n";
            source += "if(module>=sizeof(functions)/sizeof(functions[0])){return 0;}else{return functions[module](x);}}\n";
            source += "extern \"C\" unsigned int " + symbol_prefix_ + "_shard_" + tag + "_count(){return " +
                      std::to_string(offsets[shard + 1] - offsets[shard]) + "U;}\n";
            write_file(output_ / "cpp" / ("shard_" + tag + ".cpp"), source);
        }
        write_file(output_ / "cpp" / "catalog.h", header);
        write_file(output_ / "cpp" / "shards.h", manifest);
        write_file(output_ / "cpp" / "shards.txt", shard_list);
    }

    static void write_file(const fs::path& path, const std::string& contents)
    {
        std::ofstream output(path, std::ios::binary | std::ios::trunc);
        if (!output) {
            throw std::runtime_error("cannot write " + path.string());
        }
        output.write(contents.data(), static_cast<std::streamsize>(contents.size()));
        if (!output) {
            throw std::runtime_error("cannot write " + path.string());
        }
    }
};

std::uint64_t number(const std::string& text)
{
    std::size_t consumed = 0;
    unsigned long long value = std::stoull(text, &consumed);
    if (consumed != text.size()) {
        throw std::runtime_error("invalid number: " + text);
    }
    return value;
}

void usage()
{
    std::cout << "generate --output DIR [--target-bytes N] [--rules-per-module N] [--branches N] [--operations N] [--seed N] [--shards N] [--symbol-prefix PREFIX]\n"
              << "generate --output DIR --smoke-only\n";
}

}

int main(int argc, char** argv)
{
    try {
        fs::path output;
        std::uint64_t target = 3000000000ULL;
        unsigned rules = 2048;
        unsigned branches = 8;
        unsigned operations = 1;
        std::uint64_t seed = 0;
        unsigned shards = 1;
        std::string symbol_prefix = "ifelse14";
        bool smoke = false;
        for (int index = 1; index < argc; ++index) {
            std::string argument = argv[index];
            if (argument == "--help" || argument == "-h") {
                usage();
                return 0;
            }
            if (argument == "--smoke-only") {
                smoke = true;
                continue;
            }
            if (index + 1 >= argc) {
                throw std::runtime_error("missing value for " + argument);
            }
            std::string value = argv[++index];
            if (argument == "--output") {
                output = value;
            } else if (argument == "--target-bytes") {
                target = number(value);
            } else if (argument == "--rules-per-module") {
                rules = static_cast<unsigned>(number(value));
            } else if (argument == "--branches") {
                branches = static_cast<unsigned>(number(value));
            } else if (argument == "--operations") {
                operations = static_cast<unsigned>(number(value));
            } else if (argument == "--seed") {
                seed = number(value);
            } else if (argument == "--shards") {
                shards = static_cast<unsigned>(number(value));
            } else if (argument == "--symbol-prefix") {
                symbol_prefix = value;
            } else {
                throw std::runtime_error("unknown argument: " + argument);
            }
        }
        if (output.empty()) {
            throw std::runtime_error("specify --output DIR or use tools/generate70.sh");
        }
        if (fs::exists("generated") && fs::exists(output) && fs::equivalent(output, "generated")) {
            throw std::runtime_error("refusing to write the Foundation catalog");
        }
        if (!smoke && fs::exists(output / "cpp" / "module_00000.cpp")) {
            throw std::runtime_error("catalog already exists; use a fresh output directory or resume compilation");
        }
        Generator generator(output, target, rules, branches, operations, seed, shards, symbol_prefix);
        if (smoke) {
            generator.smoke_only();
        } else {
            generator.generate();
        }
        return 0;
    } catch (const std::exception& error) {
        std::cerr << "generate: " << error.what() << '\n';
        return 1;
    }
}
