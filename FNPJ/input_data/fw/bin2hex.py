import sys

if len(sys.argv) < 4:
    print("Usage: python bin2hex.py <firmware.bin> <rom.hex> <rom_case_synth.txt>")
    sys.exit(1)

bin_path, hex_path, case_path = sys.argv[1], sys.argv[2], sys.argv[3]

with open(bin_path, "rb") as f:
    data = f.read()

if len(data) % 4 != 0:
    data += b"\x00" * (4 - (len(data) % 4))

words = [int.from_bytes(data[i:i+4], "little") for i in range(0, len(data), 4)]
print(f"[bin2hex] Generated {len(words)} words ({len(data)} bytes) / 2048 words max")

if len(words) > 2048:
    print("ERROR: Firmware exceeds 8 KiB ROM!")
    sys.exit(1)

with open(hex_path, "w", encoding="utf-8", newline="\n") as f:
    for w in words:
        f.write(f"{w:08x}\n")

with open(case_path, "w", encoding="utf-8", newline="\n") as f:
    for idx, w in enumerate(words):
        f.write(f"                    11'd{idx}: r_data_r <= 32'h{w:08X};\n")
    f.write("                    default: r_data_r <= 32'h00000013; // NOP\n")