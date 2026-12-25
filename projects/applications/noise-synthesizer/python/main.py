import sys

n, seed, gain, feedback = map(int, sys.stdin.read().split())
filtered = 0
samples = []
for _ in range(n):
    seed = 48271 * seed % 2147483647
    noise = seed % 511 - 255
    filtered = (feedback * filtered + (4 - feedback) * noise) // 4
    samples.append(str(filtered * gain // 256))
print(" ".join(samples))
