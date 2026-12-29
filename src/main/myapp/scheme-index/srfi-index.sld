(define-library (myapp scheme-index srfi-index)

    (export
        make-srfi-library
        srfi-library?
        srfi-library->number
        srfi-library->status
        srfi-library->title
        srfi-library->authors
        srfi-library->library-name
        srfi-library->see-also
        srfi-library->keywords
        srfi-library->draft-date
        srfi-library->done-date
        srfi-library->string
        load-srfi-library-index
        make-srfi-library-item
        srfi-library-item?
        srfi-library-item->signature
        srfi-library-item->fragment
        srfi-library-item->source
        srfi-library-item->kind
        srfi-library-item->name
        srfi-library-item->string
        load-srfi-library-item-index
    )

    (import
        (scheme base)
        (scheme file)
        (srfi 28)
        (myapp base)
    )

    (begin

        ;;
        ;; SRFI ライブラリを表すレコード型.
        ;;
        (define-record-type <srfi-library>
            (make-srfi-library
                number
                status
                title
                authors
                library-name
                see-also
                keywords
                draft-date
                done-date)
            srfi-library?
            (number srfi-library->number)
            (status srfi-library->status)
            (title srfi-library->title)
            (authors srfi-library->authors)
            (library-name srfi-library->library-name)
            (see-also srfi-library->see-also)
            (keywords srfi-library->keywords)
            (draft-date srfi-library->draft-date)
            (done-date srfi-library->done-date))

        (define srfi-library->string
            (lambda (library)
                (define template
                    (string-append
                        "#<srfi-library"
                        " number:~s"
                        " status:~s"
                        " title:~s"
                        " authors:~s"
                        " library-name:~s"
                        " see-also:~s"
                        " keywords:~s"
                        " draft-date:~s"
                        " done-date:~s"
                        ">"))
                (format
                    template
                    (srfi-library->number library)
                    (srfi-library->status library)
                    (srfi-library->title library)
                    (srfi-library->authors library)
                    (srfi-library->library-name library)
                    (srfi-library->see-also library)
                    (srfi-library->keywords library)
                    (srfi-library->draft-date library)
                    (srfi-library->done-date library))))

        (define load-srfi-library-index
            (lambda ()
                (define file-path
                    (format "~a/external/srfi-common/admin/srfi-data.scm" *root-dir*))
                (map
                    %datum->srfi-library
                    (read-all-from-file file-path))))

        (define %datum->srfi-library
            (lambda (datum)
                (make-srfi-library
                    (alist-ref datum 'number cadr)
                    (alist-ref datum 'status cadr)
                    (alist-ref datum 'title cadr)
                    (alist-refs datum 'author cdr)
                    (alist-ref datum 'library-name cadr)
                    (alist-ref datum 'see-also cdr)
                    (alist-ref datum 'keywords cdr)
                    (alist-ref datum 'draft-date cadr)
                    (alist-ref datum 'done-date cadr))))

        ;;
        ;; SRFI ライブラリが提供する識別子を表すレコード型.
        ;;
        (define-record-type <srfi-library-item>
            (make-srfi-library-item
                signature
                fragment
                source
                kind)
            srfi-library-item?
            (signature srfi-library-item->signature)
            (fragment srfi-library-item->fragment)
            (source srfi-library-item->source)
            (kind srfi-library-item->kind))

        (define srfi-library-item->name
            (lambda (item)
                (let ((signature (srfi-library-item->signature item)))
                    (cond
                        ((list? (car signature))
                            (caar signature))
                        ((pair? (car signature))
                            (caar signature))
                        (else
                            (car signature))))))

        (define srfi-library-item->string
            (lambda (item)
                (define template
                    (string-append
                        "#<srfi-library-item"
                        " signature:~s"
                        " fragment:~s"
                        " source:~s"
                        " kind:~s"
                        ">"))
                (format
                    template
                    (srfi-library-item->signature item)
                    (srfi-library-item->fragment item)
                    (srfi-library-item->source item)
                    (srfi-library-item->kind item))))

        (define load-srfi-library-item-index
            (lambda ()
                (define file-path
                    (format "~a/external/srfi-common/index/signatures.scm" *root-dir*))
                (flatten
                    (map
                        %datum->srfi-library-item
                        (read-all-from-file file-path)))))

        (define %datum->srfi-library-item
            (lambda (datum)
                (map
                    (lambda (signature)
                        (make-srfi-library-item
                            signature
                            (alist-ref datum 'fragment cadr)
                            (alist-ref datum 'source cadr)
                            (alist-ref datum 'kind cadr)))
                    (alist-refs datum 'signature cdr))))

    )
)

