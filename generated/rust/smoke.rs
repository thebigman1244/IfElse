fn ifelse_smoke(x: u64) -> u64 {
let mut s = x ^ 0x05f0c691u64;
s ^= 0xa4284042u64;
if (x.wrapping_add(0x425fb9f3u64)) % 0xe09733a4u64 == 0x7ecead55u64 {
s = (s ^ 0x1d062706u64).wrapping_add(0xbb3da0b7u64);
s = s.wrapping_mul(0x59751a68u64).wrapping_add(0xf7ac9419u64);
}
else if (x.wrapping_add(0x95e40dcau64)) % 0x341b877bu64 == 0xd253012cu64 {
s = s.wrapping_mul(0x708a7addu64).wrapping_add(0x0ec1f48eu64);
s = (s ^ 0xacf96e3fu64).wrapping_add(0x4b30e7f0u64);
}
else if (x.wrapping_add(0xe96861a1u64)) % 0x879fdb52u64 == 0x25d75503u64 {
s = (s ^ 0xc40eceb4u64).wrapping_add(0x62464865u64);
s = s.wrapping_mul(0x007dc216u64).wrapping_add(0x9eb53bc7u64);
}
else {
s = s.wrapping_mul(0x3cecb578u64).wrapping_add(0xdb242f29u64);
s = (s ^ 0x795ba8dau64).wrapping_add(0x1793228bu64);
}
s ^= 0xb5ca9c3cu64;
if (x.wrapping_add(0x540215edu64)) % 0xf2398f9eu64 == 0x9071094fu64 {
s = (s ^ 0x2ea88300u64).wrapping_add(0xccdffcb1u64);
s = s.wrapping_mul(0x6b177662u64).wrapping_add(0x094ef013u64);
}
else if (x.wrapping_add(0xa78669c4u64)) % 0x45bde375u64 == 0xe3f55d26u64 {
s = s.wrapping_mul(0x822cd6d7u64).wrapping_add(0x20645088u64);
s = (s ^ 0xbe9bca39u64).wrapping_add(0x5cd343eau64);
}
else if (x.wrapping_add(0xfb0abd9bu64)) % 0x9942374cu64 == 0x3779b0fdu64 {
s = (s ^ 0xd5b12aaeu64).wrapping_add(0x73e8a45fu64);
s = s.wrapping_mul(0x12201e10u64).wrapping_add(0xb05797c1u64);
}
else {
s = s.wrapping_mul(0x4e8f1172u64).wrapping_add(0xecc68b23u64);
s = (s ^ 0x8afe04d4u64).wrapping_add(0x29357e85u64);
}
s ^= 0xc76cf836u64;
if (x.wrapping_add(0x65a471e7u64)) % 0x03dbeb98u64 == 0xa2136549u64 {
s = (s ^ 0x404adefau64).wrapping_add(0xde8258abu64);
s = s.wrapping_mul(0x7cb9d25cu64).wrapping_add(0x1af14c0du64);
}
else if (x.wrapping_add(0xb928c5beu64)) % 0x57603f6fu64 == 0xf597b920u64 {
s = s.wrapping_mul(0x93cf32d1u64).wrapping_add(0x3206ac82u64);
s = (s ^ 0xd03e2633u64).wrapping_add(0x6e759fe4u64);
}
else if (x.wrapping_add(0x0cad1995u64)) % 0xaae49346u64 == 0x491c0cf7u64 {
s = (s ^ 0xe75386a8u64).wrapping_add(0x858b0059u64);
s = s.wrapping_mul(0x23c27a0au64).wrapping_add(0xc1f9f3bbu64);
}
else {
s = s.wrapping_mul(0x60316d6cu64).wrapping_add(0xfe68e71du64);
s = (s ^ 0x9ca060ceu64).wrapping_add(0x3ad7da7fu64);
}
s ^= 0xd90f5430u64;
if (x.wrapping_add(0x7746cde1u64)) % 0x157e4792u64 == 0xb3b5c143u64 {
s = (s ^ 0x51ed3af4u64).wrapping_add(0xf024b4a5u64);
s = s.wrapping_mul(0x8e5c2e56u64).wrapping_add(0x2c93a807u64);
}
else if (x.wrapping_add(0xcacb21b8u64)) % 0x69029b69u64 == 0x073a151au64 {
s = s.wrapping_mul(0xa5718ecbu64).wrapping_add(0x43a9087cu64);
s = (s ^ 0xe1e0822du64).wrapping_add(0x8017fbdeu64);
}
else if (x.wrapping_add(0x1e4f758fu64)) % 0xbc86ef40u64 == 0x5abe68f1u64 {
s = (s ^ 0xf8f5e2a2u64).wrapping_add(0x972d5c53u64);
s = s.wrapping_mul(0x3564d604u64).wrapping_add(0xd39c4fb5u64);
}
else {
s = s.wrapping_mul(0x71d3c966u64).wrapping_add(0x100b4317u64);
s = (s ^ 0xae42bcc8u64).wrapping_add(0x4c7a3679u64);
}
s ^= 0xeab1b02au64;
if (x.wrapping_add(0x88e929dbu64)) % 0x2720a38cu64 == 0xc5581d3du64 {
s = (s ^ 0x638f96eeu64).wrapping_add(0x01c7109fu64);
s = s.wrapping_mul(0x9ffe8a50u64).wrapping_add(0x3e360401u64);
}
else if (x.wrapping_add(0xdc6d7db2u64)) % 0x7aa4f763u64 == 0x18dc7114u64 {
s = s.wrapping_mul(0xb713eac5u64).wrapping_add(0x554b6476u64);
s = (s ^ 0xf382de27u64).wrapping_add(0x91ba57d8u64);
}
else if (x.wrapping_add(0x2ff1d189u64)) % 0xce294b3au64 == 0x6c60c4ebu64 {
s = (s ^ 0x0a983e9cu64).wrapping_add(0xa8cfb84du64);
s = s.wrapping_mul(0x470731feu64).wrapping_add(0xe53eabafu64);
}
else {
s = s.wrapping_mul(0x83762560u64).wrapping_add(0x21ad9f11u64);
s = (s ^ 0xbfe518c2u64).wrapping_add(0x5e1c9273u64);
}
s ^= 0xfc540c24u64;
if (x.wrapping_add(0x9a8b85d5u64)) % 0x38c2ff86u64 == 0xd6fa7937u64 {
s = (s ^ 0x7531f2e8u64).wrapping_add(0x13696c99u64);
s = s.wrapping_mul(0xb1a0e64au64).wrapping_add(0x4fd85ffbu64);
}
else if (x.wrapping_add(0xee0fd9acu64)) % 0x8c47535du64 == 0x2a7ecd0eu64 {
s = s.wrapping_mul(0xc8b646bfu64).wrapping_add(0x66edc070u64);
s = (s ^ 0x05253a21u64).wrapping_add(0xa35cb3d2u64);
}
else if (x.wrapping_add(0x41942d83u64)) % 0xdfcba734u64 == 0x7e0320e5u64 {
s = (s ^ 0x1c3a9a96u64).wrapping_add(0xba721447u64);
s = s.wrapping_mul(0x58a98df8u64).wrapping_add(0xf6e107a9u64);
}
else {
s = s.wrapping_mul(0x9518815au64).wrapping_add(0x334ffb0bu64);
s = (s ^ 0xd18774bcu64).wrapping_add(0x6fbeee6du64);
}
s ^= 0x0df6681eu64;
if (x.wrapping_add(0xac2de1cfu64)) % 0x4a655b80u64 == 0xe89cd531u64 {
s = (s ^ 0x86d44ee2u64).wrapping_add(0x250bc893u64);
s = s.wrapping_mul(0xc3434244u64).wrapping_add(0x617abbf5u64);
}
else if (x.wrapping_add(0xffb235a6u64)) % 0x9de9af57u64 == 0x3c212908u64 {
s = s.wrapping_mul(0xda58a2b9u64).wrapping_add(0x78901c6au64);
s = (s ^ 0x16c7961bu64).wrapping_add(0xb4ff0fccu64);
}
else if (x.wrapping_add(0x5336897du64)) % 0xf16e032eu64 == 0x8fa57cdfu64 {
s = (s ^ 0x2ddcf690u64).wrapping_add(0xcc147041u64);
s = s.wrapping_mul(0x6a4be9f2u64).wrapping_add(0x088363a3u64);
}
else {
s = s.wrapping_mul(0xa6badd54u64).wrapping_add(0x44f25705u64);
s = (s ^ 0xe329d0b6u64).wrapping_add(0x81614a67u64);
}
s ^= 0x1f98c418u64;
if (x.wrapping_add(0xbdd03dc9u64)) % 0x5c07b77au64 == 0xfa3f312bu64 {
s = (s ^ 0x9876aadcu64).wrapping_add(0x36ae248du64);
s = s.wrapping_mul(0xd4e59e3eu64).wrapping_add(0x731d17efu64);
}
else if (x.wrapping_add(0x115491a0u64)) % 0xaf8c0b51u64 == 0x4dc38502u64 {
s = s.wrapping_mul(0xebfafeb3u64).wrapping_add(0x8a327864u64);
s = (s ^ 0x2869f215u64).wrapping_add(0xc6a16bc6u64);
}
else if (x.wrapping_add(0x64d8e577u64)) % 0x03105f28u64 == 0xa147d8d9u64 {
s = (s ^ 0x3f7f528au64).wrapping_add(0xddb6cc3bu64);
s = s.wrapping_mul(0x7bee45ecu64).wrapping_add(0x1a25bf9du64);
}
else {
s = s.wrapping_mul(0xb85d394eu64).wrapping_add(0x5694b2ffu64);
s = (s ^ 0xf4cc2cb0u64).wrapping_add(0x9303a661u64);
}
s
}
fn main() {
println!("{}", ifelse_smoke(42));
}
