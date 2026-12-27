// C++: virtual dispatch, multiple and virtual inheritance, exceptions and
// unwinding, RTTI, static initialization, templates, lambdas, containers.
#include "../common.h"
#include <algorithm>
#include <functional>
#include <map>
#include <memory>
#include <stdexcept>
#include <string>
#include <typeinfo>
#include <unordered_map>
#include <vector>

static int live_objects, dtor_runs;
struct Tracked {
  uint64_t v;
  explicit Tracked(uint64_t x) : v(x) { live_objects++; }
  Tracked(const Tracked &o) : v(o.v) { live_objects++; }
  ~Tracked() { live_objects--; dtor_runs++; }
};

struct Shape { virtual ~Shape() {} virtual uint64_t area() const = 0; virtual uint64_t id() const { return 1; } };
struct Rect : Shape { uint64_t w, h; Rect(uint64_t a, uint64_t b) : w(a), h(b) {} uint64_t area() const override { return w * h; } };
struct Square : Rect { explicit Square(uint64_t s) : Rect(s, s) {} uint64_t id() const override { return 3; } };
struct Named { virtual ~Named() {} virtual uint64_t name_hash() const { return 0x4e; } uint64_t pad = 9; };
struct NamedSquare : Square, Named {   // second base needs this-adjusting thunks
  explicit NamedSquare(uint64_t s) : Square(s) {}
  uint64_t name_hash() const override { return area() ^ 0x5a5a; }
};
struct VBase { uint64_t vb = 5; virtual ~VBase() {} virtual uint64_t get() const { return vb; } };
struct Left : virtual VBase { uint64_t l = 7; };
struct Right : virtual VBase { uint64_t r = 11; uint64_t get() const override { return vb * 2 + r; } };
struct Diamond : Left, Right { uint64_t sum() const { return l + r + vb + get(); } };

struct MyError : std::runtime_error { uint64_t code; MyError(uint64_t c) : std::runtime_error("my error"), code(c) {} };

// Throws from below frames that own objects with destructors.
ZNOINLINE static uint64_t thrower(int depth, uint64_t r) {
  Tracked t(r);
  if (depth == 0) {
    switch (r % 4) {
    case 0: throw static_cast<int>(r & 0xffff);
    case 1: throw MyError(r >> 8);
    case 2: throw std::out_of_range("range");
    default: return t.v ^ 1;
    }
  }
  return thrower(depth - 1, r) + t.v;
}

// Many values live across the throwing call: tests register restoration during unwinding.
ZNOINLINE static uint64_t catcher(uint64_t r) {
  uint64_t a = r * 3, b = r ^ 0x1111, c = r >> 3, d = r + 17, e = ~r, f = r * r, g = r << 5, k = r | 0xff00;
  double x = static_cast<double>(r & 0xffff) * 0.5, y = x + 1.25, z = x * y;
  uint64_t got = 0;
  try {
    try {
      got = thrower(static_cast<int>(r % 5), r);
    } catch (const std::out_of_range &) {
      got = 0x0a;
      throw;   // rethrow to the outer handler
    }
  } catch (int v) {
    got = static_cast<uint64_t>(v) + 1;
  } catch (const MyError &err) {
    got = err.code + 2;
  } catch (const std::exception &err) {
    got = zhash(err.what(), strlen(err.what())) + 3;
  } catch (...) {
    got = 4;
  }
  return zmix(zmix(zmix(a + b + c + d + e + f + g + k, got), zdbits(x + y)), zdbits(z));
}

template <typename T> static T tmax(T a, T b) { return a < b ? b : a; }
template <typename T, int N> struct Ring {
  T data[N] = {}; int pos = 0;
  void push(T v) { data[pos++ % N] = v; }
  T sum() const { T s = T(); for (const T &v : data) s += v; return s; }
};

static uint64_t &counter() { static uint64_t c = zu(1000); return ++c; }   // guarded local static
struct GlobalInit { uint64_t v; GlobalInit() : v(zu(41) + 1) {} ~GlobalInit() { printf("global_dtor %d\n", static_cast<int>(v)); } };
static GlobalInit global_init;
thread_local Tracked tls_tracked(77);

ZNOINLINE static uint64_t objects(uint64_t r) {
  uint64_t h = 0;
  std::vector<std::unique_ptr<Shape>> shapes;
  shapes.push_back(std::make_unique<Rect>(r & 0xff, (r >> 8) & 0xff));
  shapes.push_back(std::make_unique<Square>((r >> 16) & 0xff));
  shapes.push_back(std::make_unique<NamedSquare>((r >> 24) & 0xff));
  for (const auto &sp : shapes) {
    const Shape *s = sp.get(); const Shape &ref = *s;
    h = zmix(h, s->area() * 8 + s->id());
    h = zmix(h, static_cast<uint64_t>(dynamic_cast<const Square *>(s) != nullptr) * 2 + (dynamic_cast<const Named *>(s) != nullptr));
    h = zmix(h, static_cast<uint64_t>(typeid(ref) == typeid(Square)));
    if (const Named *nm = dynamic_cast<const Named *>(s)) h = zmix(h, nm->name_hash() + nm->pad);
  }
  Diamond dm; dm.vb = r & 0xf; VBase *vb = &dm; Right *rt = &dm;
  h = zmix(h, dm.sum() + vb->get() + rt->get() + (dynamic_cast<Left *>(vb) != nullptr));
  uint64_t (Shape::*pmf)() const = (r & 1) ? &Shape::area : &Shape::id;   // pointer to virtual member
  h = zmix(h, (shapes[r % 3].get()->*pmf)());
  return h;
}

ZNOINLINE static uint64_t library(uint64_t seed, int n) {
  uint64_t h = 0;
  std::vector<uint64_t> v; std::map<uint64_t, std::string> m; std::unordered_map<std::string, uint64_t> um;
  for (int i = 0; i < n; i++) {
    uint64_t r = zrand(&seed); v.push_back(r % 1000);
    std::string key = "k" + std::to_string(r % 97);
    m[r % 53] += key; um[key] += r & 0xff;
  }
  std::sort(v.begin(), v.end(), [](uint64_t a, uint64_t b) { return (a % 10) != (b % 10) ? (a % 10) < (b % 10) : a < b; });
  for (uint64_t x : v) h = zmix(h, x);
  for (const auto &kv : m) h = zmix(h, kv.first + zhash(kv.second.data(), kv.second.size()));
  uint64_t usum = 0; for (const auto &kv : um) usum += kv.second * kv.first.size();   // order-independent
  h = zmix(h, usum + um.size());
  uint64_t captured = seed; std::function<uint64_t(uint64_t)> fn = [&captured, n](uint64_t x) { captured += x; return captured * static_cast<uint64_t>(n); };
  h = zmix(h, fn(3) + fn(4)); h = zmix(h, captured);
  Ring<uint32_t, 5> ring; for (int i = 0; i < 12; i++) ring.push(static_cast<uint32_t>(i * i));
  h = zmix(h, ring.sum() + tmax<int>(-3, static_cast<int>(seed & 7)) + static_cast<uint64_t>(tmax(2.5, 1.5)));
  return h;
}

int main(int argc, char **argv) {
  int n = 200 * zscale(argc, argv);
  uint64_t seed = zu(31), hobj = 0, heh = 0;
  for (int i = 0; i < n; i++) {
    uint64_t r = zrand(&seed);
    hobj = zmix(hobj, objects(r)); heh = zmix(heh, catcher(r));
  }
  zout("objects", hobj); zout("exceptions", heh); zout("library", library(zu(8), n));
  zout("statics", counter() + counter() + global_init.v + tls_tracked.v);
  zout("lifetime", static_cast<uint64_t>(live_objects) * 1000000 + static_cast<uint64_t>(dtor_runs));
  return 0;
}
