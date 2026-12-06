(let* ((n (read)) (a (make-array (* n n))))
  (dotimes (i (* n n)) (setf (aref a i) (read)))
  (dotimes (y (- n 2)) (dotimes (x (- n 2))
    (format t "~d " (loop for j below 3 sum (loop for k below 3 sum (aref a (+ (* (+ y j) n) x k))))))))
