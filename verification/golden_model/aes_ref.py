import argparse
import os
import random

try:
    from Crypto.Cipher import AES

    def encrypt(key, pt):
        return AES.new(key, AES.MODE_ECB).encrypt(pt)
except ImportError:
    from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes

    def encrypt(key, pt):
        enc = Cipher(algorithms.AES(key), modes.ECB()).encryptor()
        return enc.update(pt) + enc.finalize()


KAT = [
    ("000102030405060708090a0b0c0d0e0f", "00112233445566778899aabbccddeeff", "69c4e0d86a7b0430d8cdb78070b4c55a"),
    ("2b7e151628aed2a6abf7158809cf4f3c", "3243f6a8885a308d313198a2e0370734", "3925841d02dc09fbdc118597196a0b32"),
    ("2b7e151628aed2a6abf7158809cf4f3c", "6bc1bee22e409f96e93d7e117393172a", "3ad77bb40d7a3660a89ecaf32466ef97"),
    ("2b7e151628aed2a6abf7158809cf4f3c", "ae2d8a571e03ac9c9eb76fac45af8e51", "f5d3d58503b9699de785895a96fdbaaf"),
    ("2b7e151628aed2a6abf7158809cf4f3c", "30c81c46a35ce411e5fbc1191a0a52ef", "43b1cd7f598ece23881b00e3ed030688"),
    ("2b7e151628aed2a6abf7158809cf4f3c", "f69f2445df4f9b17ad2b417be66c3710", "7b0c785e27e8ad3f8223207104725dd4"),
    ("00000000000000000000000000000000", "00000000000000000000000000000000", "66e94bd4ef8a2c3b884cfa59ca342b2e"),
]


def enc_hex(key, pt):
    return encrypt(bytes.fromhex(key), bytes.fromhex(pt)).hex()


def to_hex(value):
    return f"{value:032x}"


def kat_vectors():
    for key, pt, ct in KAT:
        got = enc_hex(key, pt)
        if got != ct:
            raise SystemExit(f"golden model mismatch on {key} {pt}: got {got}, expected {ct}")
    return KAT


def edge_vectors(rng):
    patterns = [0, (1 << 128) - 1, 1 << 127, 1, 1 << 64, rng.getrandbits(128)]
    rows = []
    for key in patterns:
        for pt in patterns:
            k, p = to_hex(key), to_hex(pt)
            rows.append((k, p, enc_hex(k, p)))
    return rows


def random_vectors(rng, count, blocks_per_key):
    rows = []
    while len(rows) < count:
        k = to_hex(rng.getrandbits(128))
        for _ in range(min(blocks_per_key, count - len(rows))):
            p = to_hex(rng.getrandbits(128))
            rows.append((k, p, enc_hex(k, p)))
    return rows


def write_file(path, rows):
    with open(path, "w") as f:
        for key, pt, ct in rows:
            f.write(f"{key} {pt} {ct}\n")
    print(f"wrote {len(rows)} vectors to {path}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default=os.path.join(os.path.dirname(__file__), "..", "vectors"))
    parser.add_argument("--count", type=int, default=1000)
    parser.add_argument("--blocks-per-key", type=int, default=20)
    parser.add_argument("--seed", type=int, default=8903)
    args = parser.parse_args()

    rng = random.Random(args.seed)
    os.makedirs(args.out, exist_ok=True)
    write_file(os.path.join(args.out, "fips197_kat.txt"), kat_vectors())
    write_file(os.path.join(args.out, "edge_vectors.txt"), edge_vectors(rng))
    write_file(os.path.join(args.out, "random_vectors.txt"), random_vectors(rng, args.count, args.blocks_per_key))


if __name__ == "__main__":
    main()
