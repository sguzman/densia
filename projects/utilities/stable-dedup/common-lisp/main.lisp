(let ((seen (make-hash-table)))
  (loop for x = (read *standard-input* nil nil) while x do
    (unless (gethash x seen) (setf (gethash x seen) t) (format t "~d " x))))
