(defun ev (x e)
  (cond ((integerp x) x) ((symbolp x) (cdr (assoc x e)))
        (t (destructuring-bind (op &rest a) x
             (case op
               (if (ev (if (zerop (ev (first a) e)) (third a) (second a)) e))
               (let (ev (third a) (acons (first a) (ev (second a) e) e)))
               (fn (lambda (v) (ev (second a) (acons (first a) v e))))
               (call (funcall (ev (first a) e) (ev (second a) e)))
               (otherwise
                (let ((u (ev (first a) e)) (v (ev (second a) e)))
                  (case op (+ (+ u v)) (- (- u v)) (* (* u v))
                    (< (if (< u v) 1 0)) (= (if (= u v) 1 0))))))))))
(loop for line = (read-line *standard-input* nil) while line
      do (let ((*read-eval* nil)) (format t "~d~%" (ev (read-from-string line) nil))))
