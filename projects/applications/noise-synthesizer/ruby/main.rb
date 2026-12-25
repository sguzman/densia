n, seed, gain, feedback = STDIN.read.split.map!(&:to_i)
filtered = 0
samples = Array.new(n) do
  seed = 48_271 * seed % 2_147_483_647
  noise = seed % 511 - 255
  filtered = (feedback * filtered + (4 - feedback) * noise).div(4)
  (filtered * gain).div(256)
end
puts samples.join(" ")
