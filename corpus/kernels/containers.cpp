// Runtime kernel: standard containers, string handling, sorting with lambdas
// and virtual dispatch (inlining of library templates, allocation, EH tables).
#include "../common.h"
#include <algorithm>
#include <map>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>

struct Op { virtual ~Op() = default; virtual uint64_t apply(uint64_t x) const = 0; };
struct AddOp : Op { uint64_t k; explicit AddOp(uint64_t v) : k(v) {} uint64_t apply(uint64_t x) const override { return x + k; } };
struct MulOp : Op { uint64_t k; explicit MulOp(uint64_t v) : k(v) {} uint64_t apply(uint64_t x) const override { return x * (k | 1); } };
struct XorShiftOp : Op { uint64_t apply(uint64_t x) const override { return x ^ (x >> 7) ^ (x << 9); } };

int main(int argc, char **argv) {
  int n = 30000 * zscale(argc, argv); uint64_t seed = zu(15), h = 0;
  std::vector<std::string> words; std::unordered_map<std::string, uint64_t> freq; std::map<uint64_t, std::vector<uint32_t>> buckets;
  std::vector<std::unique_ptr<Op>> ops;
  words.reserve(static_cast<size_t>(n));
  for (int i = 0; i < n; i++) {
    uint64_t r = zrand(&seed);
    std::string w = "w" + std::to_string(r % 5000) + (r & 0x100 ? "_x" : "") + std::string(static_cast<size_t>(r >> 60), 'z');
    freq[w] += 1; buckets[r % 257].push_back(static_cast<uint32_t>(r >> 20)); words.push_back(std::move(w));
    if (i % 64 == 0) { if (r & 1) ops.push_back(std::make_unique<AddOp>(r)); else if (r & 2) ops.push_back(std::make_unique<MulOp>(r)); else ops.push_back(std::make_unique<XorShiftOp>()); }
  }
  std::sort(words.begin(), words.end(), [](const std::string &a, const std::string &b) { return a.size() != b.size() ? a.size() < b.size() : a < b; });
  words.erase(std::unique(words.begin(), words.end()), words.end());
  for (const std::string &w : words) h = zmix(h, zhash(w.data(), w.size()) + freq[w]);
  for (auto &kv : buckets) { std::sort(kv.second.begin(), kv.second.end()); h = zmix(h, kv.first + kv.second.size() + kv.second[kv.second.size() / 2]); }
  uint64_t x = seed;
  for (int rep = 0; rep < 200; rep++) for (const auto &op : ops) x = op->apply(x);
  zout("unique_words", words.size()); zout("containers", h); zout("dispatch", x);
  return 0;
}
