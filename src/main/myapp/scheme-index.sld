(define-library (myapp scheme-index)

    (export
        make-scheme-library
        scheme-library->name
        scheme-library->title
        scheme-library=?
        scheme-library<?
        scheme-library->hash
        scheme-library->list
        scheme-library->string
        scheme-library-comparator
        load-scheme-library-index
        make-scheme-library-item
        scheme-library-item->library
        scheme-library-item->name
        scheme-library-item->signature
        scheme-library-item=?
        scheme-library-item<?
        scheme-library-item->hash
        scheme-library-item->list
        scheme-library-item->string
        scheme-library-item-comparator
        load-scheme-library-item-index
    )

    (import
        (scheme base)
        (srfi 28)
        (srfi 95)
        (srfi 128)
        (myapp base)
        (prefix
            (myapp scheme-index srfi-index)
            srfi-index:)
        (prefix
            (myapp scheme-index r7rs-small-index)
            r7rs-small-index:)
    )

    (begin

        ;;
        ;; Scheme ライブラリを表すレコード型.
        ;;
        ;; Fields:
        ;;     name: 
        ;;         ライブラリ名.
        ;;         例: "(scheme base)"
        ;;         例: "(srfi 1)"
        ;;     title:
        ;;         ライブラリのタイトル.
        ;;         例: "List Library" (SRFI-1 の場合)
        ;;
        (define-record-type <scheme-library>
            (make-scheme-library name title)
            scheme-library?
            (name scheme-library->name)
            (title scheme-library->title))

        (define scheme-library=?
            (lambda (library1 library2)
                (equal?
                    (scheme-library->list library1)
                    (scheme-library->list library2))))

        (define %scheme-library-name<?
            (lambda (library1 library2)
                (define r7rs?
                    (lambda (library)
                        (equal? (car library) 'scheme)))
                (define srfi?
                    (lambda (library)
                        (equal? (car library) 'srfi)))
                (define r7rs-library<?
                    (lambda (library1 library2)
                        (cond
                            ((and (r7rs? library1) (r7rs? library2))
                                (string<?
                                    (symbol->string (cadr library1))
                                    (symbol->string (cadr library2))))
                            ((and (r7rs? library1) (not (r7rs? library2)))
                                #t)
                            ((and (not (r7rs? library1)) (r7rs? library2))
                                #f)
                            (else
                                (symbol<? library1 library2)))))
                (define srfi-library<?
                    (lambda (library1 library2)
                        (cond
                            ((and (srfi? library1) (srfi? library2))
                                (numeric-string<?
                                    (format "~a" (cadr library1))
                                    (format "~a" (cadr library2))))
                            ((and (srfi? library1) (not (srfi? library2)))
                                #t)
                            ((and (not (srfi? library1)) (srfi? library2))
                                #f)
                            (else
                                (symbol<? library1 library2)))))
                (cond
                    ((or (r7rs? library1) (r7rs? library2))
                        (r7rs-library<? library1 library2))
                    ((or (srfi? library1) (srfi? library2))
                        (srfi-library<? library1 library2))
                    (else
                        (symbol<? library1 library2)))))

        (define scheme-library<?
            (make-record-<?
                (list
                    (cons scheme-library->name %scheme-library-name<?)
                    (cons scheme-library->title string<?))))

        (define scheme-library->hash
            (lambda (library)
                (default-hash
                    (scheme-library->list library))))

        (define scheme-library->list
            (lambda (library)
                (list
                    (scheme-library->name library)
                    (scheme-library->title library))))

        (define scheme-library->string
            (lambda (library)
                (format
                    "#<scheme-library name:~s title:~s>"
                    (scheme-library->name library)
                    (scheme-library->title library))))

        (define scheme-library-comparator
            (make-comparator
                scheme-library?
                scheme-library=?
                scheme-library<?
                scheme-library->hash))

        (define load-scheme-library-index
            (lambda ()
                (define r7rs-small-libraries
                    (map
                        (lambda (item)
                            (make-scheme-library
                                (list
                                    'scheme
                                    (r7rs-small-index:r7rs-small-library->name item))
                                (r7rs-small-index:r7rs-small-library->title item)))
                        (r7rs-small-index:load-r7rs-small-library-index)))
                (define srfi-libraries
                    (map
                        (lambda (item)
                            (make-scheme-library
                                (list
                                    'srfi
                                    (srfi-index:srfi-library->number item))
                                (srfi-index:srfi-library->title item)))
                        (srfi-index:load-srfi-library-index)))
                (define uniqued-libraries
                    (unique
                        scheme-library-comparator
                        (append r7rs-small-libraries srfi-libraries)))
                (define sorted-libraries
                    (sort uniqued-libraries scheme-library<?))
                sorted-libraries))

        ;;
        ;; Scheme ライブラリが提供する識別子を表すレコード型.
        ;;
        ;; Fields:
        ;;     library: 識別子を提供しているライブラリ (例: "(srfi 1)")
        ;;     name: 識別子の名前 (例: "iota")
        ;;     signature: TODO
        ;;
        (define-record-type <scheme-library-item>
            (make-scheme-library-item library name signature)
            scheme-library-item?
            (library scheme-library-item->library)
            (name scheme-library-item->name)
            (signature scheme-library-item->signature))

        (define scheme-library-item=?
            (lambda (item1 item2)
                (equal?
                    (scheme-library-item->list item1)
                    (scheme-library-item->list item2))))

        (define %scheme-library-item-library<?
            %scheme-library-name<?)

        (define scheme-library-item<?
            (make-record-<?
                (list
                    (cons
                        scheme-library-item->library
                        %scheme-library-item-library<?)
                    (cons
                        (lambda (item)
                            (symbol->string
                                (scheme-library-item->name item)))
                        string<?)
                    (cons
                        (lambda (item)
                            (format
                                "~a"
                                (scheme-library-item->signature item)))
                        string<?))))

        (define scheme-library-item->hash
            (lambda (item)
                (default-hash
                    (scheme-library-item->list item))))

        (define scheme-library-item->list
            (lambda (item)
                (list
                    (scheme-library-item->library item)
                    (scheme-library-item->name item)
                    (scheme-library-item->signature item))))

        (define scheme-library-item->string
            (lambda (item)
                (format
                    "#<scheme-library-item library:~s name:~s signature:~s>"
                    (scheme-library-item->library item)
                    (scheme-library-item->name item)
                    (scheme-library-item->signature item))))

        (define scheme-library-item-comparator
            (make-comparator
                scheme-library-item?
                scheme-library-item=?
                scheme-library-item<?
                scheme-library-item->hash))

        (define load-scheme-library-item-index
            (lambda ()
                (define r7rs-small-library-items
                    (map
                        (lambda (item)
                            (make-scheme-library-item
                                (r7rs-small-index:r7rs-small-library-item->library item)
                                (r7rs-small-index:r7rs-small-library-item->name item)
                                ; TODO シグネチャの情報を追加する.
                                '()))
                        (r7rs-small-index:load-r7rs-small-library-item-index)))
                (define srfi-library-items
                    (map
                        (lambda (item)
                            (make-scheme-library-item
                                (srfi-index:srfi-library-item->source item)
                                (srfi-index:srfi-library-item->name item)
                                (srfi-index:srfi-library-item->signature item)))
                        (srfi-index:load-srfi-library-item-index)))
                (define uniqued-items
                    (unique
                        scheme-library-item-comparator
                        (append r7rs-small-library-items srfi-library-items)))
                (define sorted-items
                    (sort uniqued-items scheme-library-item<?))
                sorted-items))

    )
)

