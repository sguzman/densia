(let* ((a (with-input-from-string (s (read-line))
            (loop for x = (read s nil nil) while x collect x)))
       (total (reduce #'+ a)))
  (format t "~d~%" (- (* (length a) (reduce #'+ (mapcar (lambda (x) (* x x)) a))) (* total total))))
