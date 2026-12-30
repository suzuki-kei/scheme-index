(import
    (scheme base)
    (scheme process-context)
    (scheme write)
    (srfi 1)
    (srfi 13)
    (srfi 28)
    (srfi 162)
    (myapp base)
    (myapp options)
    (myapp scheme-index))

(define main
    (lambda ()
        (let ((options (get-options)))
            (cond
                ((options->help? options)
                    (print-usage))
                ((options->list? options)
                    (list-by-keyword
                        (get-list-keyword options)))
                ((options->generate-imports? options)
                    (generate-imports
                        (options->generate-imports-input-file options)))
                ((options->search-library? options)
                    (search-library-by-keyword
                        (get-search-library-keyword options)))
                (else
                    (error "Bug"))))
        0))

(define get-options
    (lambda ()
        (string->options
            (cdr (command-line)))))

(define get-list-keyword
    (lambda (options)
        (let ((keyword (options->list-keyword options)))
            (cond
                ((equal? keyword #f)
                    "")
                (else
                    keyword)))))

(define get-search-library-keyword
    (lambda (options)
        (let ((keyword (options->search-library-keyword options)))
            (cond
                ((equal? keyword #f)
                    "")
                (else
                    keyword)))))

(define print-usage
    (lambda ()
        (define file-path
            (format "~a/src/main/myapp/usage.txt" *root-dir*))
        (display
            (load-text-from-file file-path))
        (newline)))

; TODO 完全一致したものを優先して表示する
(define list-by-keyword
    (lambda (keyword)
        (define filtered-items
            (filter
                (lambda (item)
                    (let ((name (scheme-library-item->name item)))
                        (string-contains
                            (symbol->string name)
                            keyword)))
                (load-scheme-library-item-index)))
        (define formatted-items
            (map
                (lambda (item)
                    (format
                        "~a ~a~%"
                        (scheme-library-item->name item)
                        (scheme-library-item->library item)))
                filtered-items))
        (define uniqued-items
            (unique
                string-comparator
                formatted-items))
        (for-each
            display
            uniqued-items)))

(define search-library-by-keyword
    (lambda (keyword)
        (define filtered-libraries
            (filter
                (lambda (library)
                    (let ((name (scheme-library->name library)))
                        (string-contains
                            (format "~a" name)
                            keyword)))
                (load-scheme-library-index)))
        (define formatted-libraries
            (map
                (lambda (library)
                    (format
                        "~a ~a~%"
                        (scheme-library->name library)
                        (scheme-library->title library)))
                filtered-libraries))
        (for-each
            display
            formatted-libraries)))

(define generate-imports
    (lambda (input-file)
        (display "generate-imports: Not implemented")
        (newline)))

(exit
    (main))

