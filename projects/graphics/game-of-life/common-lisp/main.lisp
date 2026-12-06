(let* ((n (read)) (a (make-array (* n n))))
  (dotimes (i (* n n)) (setf (aref a i) (read)))
  (loop for y from 1 below (1- n) do (loop for x from 1 below (1- n) do
    (let ((s (loop for j from (1- y) to (1+ y) sum (loop for k from (1- x) to (1+ x) sum (aref a (+ (* j n) k))))))
      (format t "~d " (if (or (= s 3) (and (= s 4) (= 1 (aref a (+ (* y n) x))))) 1 0))))))
