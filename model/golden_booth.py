#!/usr/bin/env python3
"""
Golden Model: Parameterized Signed Radix-4 Booth Multiplier
Nama Lengkap   : Nizham Faris Hasbillah
NIM            : 101032400142
Dosen Pengampu : [HBQ]
Program Studi  : S1 Teknik Komputer, Telkom University

Memodelkan perilaku bit-level yang identik dengan rtl/booth_mult_core.v
dan memverifikasi secara exhaustive untuk seluruh 65.536 pasangan 8-bit signed
serta kasus batas (edge cases) 16-bit signed.
"""

def to_signed(val: int, width: int) -> int:
    mask = (1 << width) - 1
    val &= mask
    if val & (1 << (width - 1)):
        return val - (1 << width)
    return val

def radix4_booth_mult_rtl(a: int, b: int, width: int = 8) -> int:
    assert width >= 4 and width % 2 == 0, "WIDTH harus genap dan >= 4"
    steps = width // 2
    acc_w = width + 2

    m_reg = to_signed(a, width)
    m_ext = to_signed(m_reg, acc_w)
    m_2x  = m_ext << 1

    acc    = 0
    q_reg  = b & ((1 << width) - 1)
    q_prev = 0

    for _ in range(steps):
        triplet = ((q_reg & 0x3) << 1) | q_prev
        if triplet in (0b000, 0b111):
            acc_next = acc
        elif triplet in (0b001, 0b010):
            acc_next = acc + m_ext
        elif triplet == 0b011:
            acc_next = acc + m_2x
        elif triplet == 0b100:
            acc_next = acc - m_2x
        else:  # 0b101, 0b110
            acc_next = acc - m_ext

        acc_next = to_signed(acc_next, acc_w)
        # Arithmetic right shift {acc_next, q_reg} by 2 bits
        low2_acc = acc_next & 0x3
        q_prev_next = (q_reg >> 1) & 0x1
        q_reg = (low2_acc << (width - 2)) | (q_reg >> 2)
        acc = to_signed(acc_next >> 2, acc_w)
        q_prev = q_prev_next

    prod_bits = ((acc & ((1 << width) - 1)) << width) | q_reg
    return to_signed(prod_bits, 2 * width)

def main():
    print("=" * 64)
    print("GOLDEN MODEL VERIFICATION - RADIX-4 BOOTH MULTIPLIER")
    print("Nama  : Nizham Faris Hasbillah")
    print("NIM   : 101032400142")
    print("Dosen : [HBQ]")
    print("=" * 64)

    # 1. Exhaustive 8-bit signed (256 x 256 = 65,536 pairs)
    errors_8 = 0
    for a in range(-128, 128):
        for b in range(-128, 128):
            expected = a * b
            got = radix4_booth_mult_rtl(a, b, width=8)
            if got != expected:
                print(f"[FAIL 8-bit] {a} * {b}: expected {expected}, got {got}")
                errors_8 += 1
                if errors_8 >= 10:
                    break
        if errors_8 >= 10:
            break

    if errors_8 == 0:
        print("[PASS] Exhaustive 8-bit signed: 65,536 / 65,536 vectors matched.")
    else:
        print(f"[FAIL] Exhaustive 8-bit signed: {errors_8} mismatches.")

    # 2. Directed 16-bit signed edge cases
    edge_16 = [
        (0, 0), (0, -32768), (32767, 0),
        (1, 1), (-1, -1), (1, -32768), (-1, -32768),
        (-32768, -32768), (-32768, 32767), (32767, -32768), (32767, 32767),
        (12345, -6789), (-21845, 21845), (-16384, 2),
    ]
    errors_16 = 0
    for a, b in edge_16:
        expected = a * b
        got = radix4_booth_mult_rtl(a, b, width=16)
        if got != expected:
            print(f"[FAIL 16-bit] {a} * {b}: expected {expected}, got {got}")
            errors_16 += 1

    if errors_16 == 0:
        print(f"[PASS] Directed 16-bit edge cases: {len(edge_16)} / {len(edge_16)} matched.")
    else:
        print(f"[FAIL] Directed 16-bit edge cases: {errors_16} mismatches.")

if __name__ == "__main__":
    main()
