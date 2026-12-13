(import
    (scheme base)
    (scheme process-context)
    (scheme write)
    (srfi 28)
    (myapp base)
    (myapp scheme-index))

(define main
    (lambda ()
        (print-library-index)
        (print-library-item-index)
        0))

(define print-library-index
    (lambda ()
        (for-each
            (lambda (library)
                (display
                    (format
                        "~a ~a~%"
                        (scheme-library->name library)
                        (scheme-library->title library))))
            (load-scheme-library-index))))

(define print-library-item-index
    (lambda ()
        (for-each
            (lambda (item)
                (display
                    (format
                        "~a ~a ~a~%"
                        (scheme-library-item->library item)
                        (scheme-library-item->name item)
                        (scheme-library-item->signature item))))
            (load-scheme-library-item-index))))

(exit
    (main))

