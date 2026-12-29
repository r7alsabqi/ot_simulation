"""Generates the monitor tones in assets/sounds. Run from the project root."""
import math, struct, wave

RATE = 22050

def tone(freq, seconds, volume):
    n = int(RATE * seconds)
    fade = int(RATE * .008)  # avoids clicks
    return [volume * min(1, i / fade, (n - i) / fade) * math.sin(2 * math.pi * freq * i / RATE) for i in range(n)]

def save(name, samples):
    with wave.open(f'assets/sounds/{name}.wav', 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes(b''.join(struct.pack('<h', int(s * 32767)) for s in samples))

# Pulse beep: one semitone lower for each 1% fall in SpO2.
for spo2 in range(86, 101, 2):
    save(f'beep_{spo2}', tone(880 * 2 ** ((spo2 - 100) / 12), .1, .45))

gap = [0] * int(RATE * .1)
alarm = []
for f in (988, 784, 988):
    alarm += tone(f, .18, .5) + gap
save('alarm', alarm)
