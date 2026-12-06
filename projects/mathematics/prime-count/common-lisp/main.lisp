(defun prime-p (x)
  (loop for d from 2 to (isqrt x) never (zerop (mod x d))))
(format t "~d~%" (loop for x from 2 to (read) count (prime-p x)))
