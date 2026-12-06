(let ((s (read-line)) (n 0) (inside nil))
  (loop for c across s do (if (char= c #\Space) (setf inside nil) (unless inside (incf n) (setf inside t))))
  (format t "~d~%" n))
