# 📡 Morse Code Encoder/Decoder — Network + Hardware Simulation

A full-stack Morse code system that bridges **Python networking** and **SystemVerilog hardware simulation**. A secret message travels over a TCP socket, gets saved to disk, and is then loaded into a clocked digital circuit that encodes it into Morse code bit-by-bit — and decodes it back in real time.

---

## 🧠 How It Works

```
[Sender PC]                    [Receiver PC / Same Machine]
sender.py  ──── TCP/IP ────▶  receiver.py  ──▶  transmission_log.txt
                                                        │
                                                        ▼
                                              testbench.sv (reads file)
                                                        │
                                                        ▼
                                              morse_encoder  (design.sv)
                                                        │  morse_line (bits)
                                                        ▼
                                              morse_decoder  (design.sv)
                                                        │
                                                        ▼
                                               ASCII output in terminal
```

1. `sender.py` sends a message over TCP to `receiver.py`
2. `receiver.py` saves the message (uppercased) to `transmission_log.txt`
3. The SystemVerilog testbench reads this file and feeds each character into `morse_encoder`
4. The encoder outputs a serial Morse bitstream (dots = `1`, dashes = `111`)
5. `morse_decoder` listens on the same wire and reconstructs the ASCII characters
6. Decoded text is printed live in the simulation terminal

---

## 📁 File Structure

```
MorseProject/
├── design.sv            # Verilog: morse_encoder + morse_decoder modules
├── testbench.sv         # Verilog: top-level testbench, reads transmission_log.txt
├── sender.py            # Python: TCP client — sends the secret message
├── receiver.py          # Python: TCP server — receives and saves the message
└── README.md
```

---

## ⚙️ Prerequisites

| Tool | Purpose | Install |
|------|---------|---------|
| Python 3 | Run sender/receiver scripts | [python.org](https://python.org) |
| Icarus Verilog (`iverilog`) | Compile SystemVerilog | `brew install icarus-verilog` / `sudo apt install iverilog` |
| `vvp` | Run compiled simulation | Included with Icarus Verilog |

---

## 🚀 Step-by-Step Usage

### Step 1 — Navigate to the project folder

```bash
cd ~/Desktop/MorseProject
```

### Step 2 — Start the receiver (in Terminal 1)

```bash
python3 receiver.py
```

You should see:
```
Listening for your friend's transmission on port 8080...
```

### Step 3 — Send a message (in Terminal 2)

```bash
python3 sender.py
```

Enter your secret message when prompted. Example:
```
Enter the secret message to transmit: HELLO WORLD
Message fired across the network successfully!
```

The receiver will save it to `transmission_log.txt`.

### Step 4 — Compile the Verilog

```bash
iverilog -o sim design.sv testbench.sv
```

### Step 5 — Run the simulation

```bash
vvp sim
```

Expected output:
```
----------------------------------
LIVE TRANSMISSION DETECTED...
DECODED OUTPUT: HELLO WORLD
TRANSMISSION COMPLETE.
----------------------------------
```

---

## 🔌 Network Configuration

| Mode | sender.py host | receiver.py host |
|------|---------------|-----------------|
| Same machine (default) | `127.0.0.1` | `127.0.0.1` |
| Two computers (same network) | Receiver's local IP | `0.0.0.0` |

To find your local IP:
- **macOS/Linux:** `ifconfig` or `ip a`
- **Windows:** `ipconfig`

> ⚠️ If using two machines, make sure your firewall allows inbound connections on port `8080`.

---

## 🔬 Hardware Design Details

### Encoder (`morse_encoder`)

- Takes an 8-bit ASCII character as input
- Uses a 24-bit shift register to serialize the Morse pattern MSB-first
- Supports full A–Z alphabet, space (`0x20`), and apostrophe (`'`)
- Encoding: `1` = signal on (dot = `1`, dash = `111`), `0` = gap
- `ready` signal goes low during transmission, high when idle

### Decoder (`morse_decoder`)

- Includes a 2-stage synchronizer for clean edge detection
- Uses saturated counters (max 15 clock cycles) to measure dot vs dash durations
- Falling edge detection classifies each symbol
- 3T silence gap → end of character
- 7T silence gap → space between words
- Outputs valid ASCII on `ascii_out` with a 1-cycle `valid_out` pulse

### Morse Timing (clock cycles)

| Symbol | Duration |
|--------|----------|
| Dot | 1T |
| Dash | 3T |
| Inter-symbol gap | 1T |
| Inter-character gap | 3T |
| Inter-word gap | 7T |

---

## 🧪 Supported Characters

**Letters:** A–Z (case-insensitive, receiver uppercases input)  
**Space** (inter-word gap)  
**Apostrophe `'`** (`.----. `)  
Unknown characters are skipped gracefully.

---

## 📝 License

MIT License — free to use, modify, and share.

---

## 💡 Ideas for Extension

- Add number support (0–9) to the encoder/decoder LUTs
- Implement a buzzer output for audio Morse playback
- Replace the Python socket with an actual UART transmitter in Verilog
- Add a waveform dump (`$dumpfile`) to view signals in GTKWave
