import pathlib
import sys


def record(address, kind, data):
    payload = bytes((len(data), address >> 8, address & 255, kind)) + data
    return ":" + (payload + bytes((-sum(payload) & 255,))).hex().upper()


binary = pathlib.Path(sys.argv[1]).read_bytes()
if len(binary) > 16384:
    raise SystemExit("Program exceeds 16 KiB of on-chip memory")
memory = binary.ljust(16384, b"\0")
words = [memory[offset:offset + 4][::-1] for offset in range(0, len(memory), 4)]
rows = [record(offset, 0, word) for offset, word in enumerate(words)]
rows.append(record(0, 1, b""))
pathlib.Path(sys.argv[2]).write_text("\n".join(rows) + "\n", encoding="ascii")

if len(sys.argv) > 3:
    pathlib.Path(sys.argv[3]).write_text(
        "\n".join(word.hex() for word in words) + "\n", encoding="ascii"
    )
