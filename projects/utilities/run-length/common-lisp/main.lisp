(let ((v (read)) (n 1))
  (loop for x = (read *standard-input* nil nil) while x do
    (if (= x v) (incf n) (progn (format t "~d ~d~%" v n) (setf v x n 1))))
  (format t "~d ~d~%" v n))
