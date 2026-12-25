(let* ((*read-eval* nil) (x (read)) (n (read))
       (nodes (loop repeat n collect (list (read) (read))))
       (fragments nil) (stack nil))
  (dolist (node (reverse nodes))
    (destructuring-bind (op arg) node
      (case op
        (0 (push (list arg) fragments))
        (1 (push (list -5) fragments))
        (5 (push (append (pop fragments) (list -4)) fragments))
        (otherwise
         (let ((left (pop fragments)) (right (pop fragments)))
           (push (append left right (list (- 1 op))) fragments))))))
  (dolist (ins (first fragments))
    (case ins
      (-5 (push x stack))
      (-4 (push (- (pop stack)) stack))
      ((-1 -2 -3)
       (let ((b (pop stack)) (a (pop stack)))
         (push (case ins (-1 (+ a b)) (-2 (- a b)) (-3 (* a b))) stack)))
      (otherwise (push ins stack))))
  (format t "~d~%" (first stack)))
