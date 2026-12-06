(let ((x (read)) (a 0))
  (loop for c = (read *standard-input* nil nil) while c do (setf a (+ (* a x) c)))
  (format t "~d~%" a))
