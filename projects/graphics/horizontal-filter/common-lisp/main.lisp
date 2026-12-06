(let ((a (loop for x = (read *standard-input* nil nil) while x collect x)))
  (loop for (x y z) on a while z do (format t "~d " (+ x y z))))
