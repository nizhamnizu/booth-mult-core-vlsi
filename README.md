# Radix-4 Booth Multiplier Core (`booth_mult_core.v`)

- **Nama Lengkap**: Nizham Faris Hasbillah
- **NIM**: 101032400142
- **Dosen Pengampu**: `[HBQ]`
- **Program Studi**: S1 Teknik Komputer, Telkom University

## Struktur Repositori

```text
.
├── rtl/
│   └── booth_mult_core.v      # Modul RTL Verilog-2001 synthesizable (default WIDTH=8)
├── tb/
│   └── tb_booth_mult_core.v   # Self-checking testbench + VCD waveform dump
├── model/
│   └── golden_booth.py        # Golden model Python (verifikasi exhaustive 65.536 vektor)
├── fpga/
│   ├── constraints.sdc        # Constraint timing Intel Quartus (20 ns / 50 MHz)
│   └── run_quartus.tcl        # Skrip TCL opsional untuk kompilasi Quartus
├── openlane/
│   ├── config.json            # Konfigurasi LibreLane / OpenLane (Sky130A, 10 ns / 100 MHz)
│   └── constraints.sdc        # Constraint timing OpenLane/OpenROAD
├── docs/
│   └── Laporan_Booth_Mult_Core_Nizham.pdf
└── README.md
```

## 1. Menjalankan Golden Model Python

```bash
python3 model/golden_booth.py
```

## 2. Simulasi & Verifikasi Fungsional (Icarus Verilog + GTKWave)

Di WSL Ubuntu 24.04:

```bash
iverilog -g2001 -Wall -o sim_booth rtl/booth_mult_core.v tb/tb_booth_mult_core.v
vvp sim_booth
gtkwave booth_mult_core.vcd
```

Pastikan output terminal menampilkan `ALL TESTS PASSED` beserta identitas **Nizham Faris Hasbillah - 101032400142** saat mengambil screenshot.

## 3. Sintesis & Timing FPGA (Intel Quartus Prime)

Opsi A (GUI Quartus):
1. Buat project baru dengan top-level entity `booth_mult_core`.
2. Tambahkan `rtl/booth_mult_core.v` dan `fpga/constraints.sdc`.
3. Jalankan **Start Compilation**.
4. Buka **Flow Summary** (Logic Elements/ALMs, Registers) dan **Timing Analyzer** → **Slow 1100mV 85C Model** → **Fmax Summary**.

Opsi B (CLI TCL):
```bash
cd fpga
quartus_sh -t run_quartus.tcl
```

## 4. Aliran Fisik RTL-to-GDSII (LibreLane / OpenLane - SkyWater 130nm)

```bash
cd openlane
librelane config.json
# atau jika menggunakan OpenLane:
# openlane config.json
```

File hasil akhir `.gds`, laporan DRC/LVS, dan timing STA berada di folder `openlane/runs/<run_tag>/final/`.
Untuk melihat tata letak `.gds`:

```bash
klayout openlane/runs/<run_tag>/final/gds/booth_mult_core.gds
```

## 5. Push ke GitHub (`nizhamnizu`)

```bash
git init
git add .
git commit -m "Implementasi booth_mult_core Radix-4 Booth RTL, TB, FPGA & OpenLane"
git branch -M main
git remote add origin https://github.com/nizhamnizu/<nama-repo>.git
git push -u origin main
```
