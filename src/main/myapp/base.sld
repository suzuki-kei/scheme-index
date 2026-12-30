(define-library (myapp base)

    (export
        *root-dir*
        atom?
        symbol<?
        numeric-string?
        numeric-string<?
        flatten
        unique
        alist-ref
        alist-refs
        load-text-from-file
        load-text-from-port
        ; TODO read-dada-from-file, read-dada-from-port に変更する
        read-all-from-file
        read-all-from-port
        make-record-<?
    )

    (import
        (scheme base)
        (scheme char)
        (scheme file)
        (scheme process-context)
        (scheme read)
        (srfi 1)
        (srfi 13)
        (srfi 28)
        (srfi 113)
        (srfi 128)
    )

    (begin

        (define %get-environment-variable
            (lambda (name)
                (let ((value (get-environment-variable name)))
                    (cond
                        (value
                            value)
                        (else
                            (error
                                (format
                                    "environment variable ~s is not set.~%"
                                    name)))))))

        (define *root-dir*
            (%get-environment-variable "ROOT_DIR"))

        (define error
            (lambda x
                (write x)
                (newline)))

        (define atom?
            (lambda (x)
                (and
                    (not (null? x))
                    (not (pair? x)))))

        (define symbol<?
            (lambda (symbol1 symbol2)
                (string<?
                    (symbol->string symbol1)
                    (symbol->string symbol2))))

        (define numeric-string?
            (lambda (string)
                (string-every char-numeric? string)))

        (define numeric-string<?
            (lambda (string1 string2)
                (cond
                    ((and (numeric-string? string1) (numeric-string? string2))
                        (<
                            (string->number string1)
                            (string->number string2)))
                    (else
                        (string<? string1 string2)))))

        (define flatten
            (lambda (xs)
                (cond
                    ((null? xs)
                        '())
                    ((atom? (car xs))
                        (cons
                            (car xs)
                            (flatten (cdr xs))))
                    (else
                        (append
                            (flatten (car xs))
                            (flatten (cdr xs)))))))

        (define unique
            (lambda (comparator xs)
                (define folder
                    (lambda (x accumulator)
                        (let ((set (car accumulator))
                              (uniqued (cdr accumulator)))
                            (cond
                                ((set-contains? set x)
                                    accumulator)
                                (else
                                    (cons
                                        (set-adjoin set x)
                                        (cons x uniqued)))))))
                (reverse
                    (cdr
                        (fold
                            folder
                            (cons
                                (set comparator)
                                '())
                            xs)))))

        (define alist-ref
            (lambda (alist key entry->value)
                (let ((entry (assoc key alist)))
                    (cond
                        (entry
                            (entry->value entry))
                        (else
                            #f)))))

        (define alist-refs
            (lambda (alist key entry->value)
                (map
                    entry->value
                    (filter
                        (lambda (entry)
                            (equal? (car entry) key))
                        alist))))

        (define load-text-from-file
            (lambda (file-path)
                (call-with-input-file file-path load-text-from-port)))

        (define load-text-from-port
            (lambda (port)
                (define accumulate
                    (lambda (port lines)
                        (let ((line (read-line port)))
                            (cond
                                ((eof-object? line)
                                    (string-join
                                        (reverse lines)
                                        "\n"))
                                (else
                                    (accumulate
                                        port
                                        (cons line lines)))))))
                (accumulate port '())))

        (define read-all-from-file
            (lambda (file-path)
                (call-with-input-file file-path read-all-from-port)))

        (define read-all-from-port
            (lambda (port)
                (define accumulate
                    (lambda (port datum-list)
                        (let ((datum (read port)))
                            (cond
                                ((eof-object? datum)
                                    (reverse datum-list))
                                (else
                                    (accumulate
                                        port
                                        (cons datum datum-list)))))))
                (accumulate port '())))

        (define make-record-<?
            (lambda (getter-less?-pairs)
                (lambda (record1 record2)
                    (%record-<? record1 record2 getter-less?-pairs))))

        (define %record-<?
            (lambda (record1 record2 getter-less?-pairs)
                (cond
                    ((null? getter-less?-pairs)
                        #f)
                    (else
                        (let ((getter (caar getter-less?-pairs))
                              (less? (cdar getter-less?-pairs)))
                            (cond
                                ((less? (getter record1) (getter record2))
                                    #t)
                                ((less? (getter record2) (getter record1))
                                    #f)
                                (else
                                    (%record-<?
                                        record1
                                        record2
                                        (cdr getter-less?-pairs)))))))))

    )
)

