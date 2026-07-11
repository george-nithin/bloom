import wave
import struct
import math

# Parameters
sample_rate = 44100
duration = 10.0 # seconds
freq1 = 220.0 # A3
freq2 = 277.18 # C#4
freq3 = 329.63 # E4
amplitude = 10000

# Create wave file
with wave.open('assets/audio/calm_yoga.wav', 'w') as obj:
    obj.setnchannels(1) # mono
    obj.setsampwidth(2)
    obj.setframerate(sample_rate)
    
    for i in range(int(sample_rate * duration)):
        # Generate a chord (A major) with slow modulation for "calm" effect
        t = float(i) / sample_rate
        mod = 0.5 + 0.5 * math.sin(2 * math.pi * 0.1 * t) # slow LFO
        val = math.sin(2.0 * math.pi * freq1 * t)
        val += math.sin(2.0 * math.pi * freq2 * t)
        val += math.sin(2.0 * math.pi * freq3 * t)
        val *= (amplitude / 3) * mod
        
        data = struct.pack('<h', int(val))
        obj.writeframesraw(data)

print("Generated calm_yoga.wav")
