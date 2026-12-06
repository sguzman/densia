(loop for x = (read *standard-input* nil nil) while x do
  (format t "~d " (if (>= x 128) 255 0)))
