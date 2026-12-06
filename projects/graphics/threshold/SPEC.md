# Grayscale raster threshold

Read one nonempty line of 8-bit grayscale samples in row-major order, separated by one ASCII space. Replace each sample >=128 with 255 and each smaller sample with 0. Output every transformed sample in original order, separated by whitespace (line breaks allowed). Exact vector validation checks length and every element, not a checksum. Five fixtures, including 1024 and 16384 pixels timed. Parsing and output serialization included; no external dependencies.
