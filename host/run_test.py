#ECE 8903: FPGA Design and Verification
#Receive plaintext and ciphertext via UART, run Golden Model Scoreboard
import sys
import serial
from Crypto.Cipher import AES

CHUNK_BLOCKS = 128
BLOCK_BYTES = 16

port, tests_file = sys.argv[1:3] #Enter FPGA Connected Port and Test File
ser = serial.Serial(port, 115200, timeout=30)

def wait_for(word):
    while True:
        line = ser.readline().decode(errors="replace").strip()

        if line == word:
            return
        if line.startswith("ERR"):
            sys.exit("Board Error: " + line)
        if not line:
            sys.exit("Timed Out waiting for: " + word)

with open(tests_file) as f:
    for line in f:
        if not line.strip():
            continue

        key, blocks = line.split()
        blocks = int(blocks)
        cipher = AES.new(bytes.fromhex(key), AES.MODE_ECB)

        wait_for("TEST")
        bad = 0

        for start in range(0, blocks, CHUNK_BLOCKS):
            count =  min(CHUNK_BLOCKS, blocks - start)
            size = count * BLOCK_BYTES

            wait_for("DATA")

            plain = ser.read(size)
            encrypt = ser.read(size)

            if len(plain) != size or len(encrypt) != size:
                sys.exit("Incomplete UART Transfer")

            for i in range(0, size, BLOCK_BYTES):
                p = plain[i:i + BLOCK_BYTES]
                c = encrypt[i:i + BLOCK_BYTES]

                if cipher.encrypt(p) != c:
                    bad += 1
        wait_for("DONE")
        result = "PASS" if bad == 0 else f"FAIL, {bad} bad blocks"
        print(key, blocks, "blocks:", result)
wait_for("ALLDONE")
ser.close()
print("All tests finished")


