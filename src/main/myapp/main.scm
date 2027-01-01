(import
    (scheme base)
    (scheme process-context)
    (scheme write)
    (srfi 1)
    (srfi 8)
    (srfi 13)
    (srfi 28)
    (srfi 162)
    (myapp base)
    (myapp options)
    (myapp scheme-index))

(define main
    (lambda ()
        (receive
            (options error-message)
            (get-options)
            (cond
                ((equal? options #f)
                    (error error-message))
                ((options->help? options)
                    (print-usage))
                ((and (options->find? options)
                      (options->reverse? options))
                    (find-libraries
                        (options->find-keyword options)))
                ((and (options->find? options)
                      (not (options->reverse? options)))
                    (find-identifiers
                        (options->find-keyword options)))
                ((and (options->list? options)
                      (options->reverse? options))
                    (list-libraries
                        (options->list-keyword options)))
                ((and (options->list? options)
                      (not (options->reverse? options)))
                    (list-identifiers
                        (options->list-keyword options)))
                ((options->generate-imports? options)
                    (generate-imports
                        (options->generate-imports-file options)))
                (else
                    (error "Bug"))))
        0))

(define get-options
    (lambda ()
        (string->options
            (cdr (command-line)))))

(define print-usage
    (lambda ()
        (define file-path
            (format "~a/src/main/myapp/usage.txt" *root-dir*))
        (display
            (load-text-from-file file-path))
        (newline)))

(define find-libraries
    (lambda (keyword)
        (define exact-match? #t)
        (search-libraries keyword exact-match?)))

(define find-identifiers
    (lambda (keyword)
        (define exact-match? #t)
        (search-identifiers keyword exact-match?)))

(define list-libraries
    (lambda (keyword)
        (define exact-match? #f)
        (search-libraries keyword exact-match?)))

(define list-identifiers
    (lambda (keyword)
        (define exact-match? #f)
        (search-identifiers keyword exact-match?)))

; TODO 完全一致したものを優先して表示する
(define search-libraries
    (lambda (keyword exact-match?)
        (define match?
            (if exact-match? string=? string-contains))
        (define filtered-libraries
            (filter
                (lambda (library)
                    (let ((name (scheme-library->name library)))
                        (match?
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

; TODO 完全一致したものを優先して表示する
(define search-identifiers
    (lambda (keyword exact-match?)
        (define match?
            (if exact-match? string=? string-contains))
        (define filtered-items
            (filter
                (lambda (item)
                    (let ((name (scheme-library-item->name item)))
                        (match?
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

(define generate-imports
    (lambda (file)
        (display "generate-imports: Not implemented")
        (newline)))

(exit
    (main))

