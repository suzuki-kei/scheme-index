(define-library (myapp scheme-index)

    (export
        load-srfi-index
        load-definitions
        srfi-index-item?
        srfi-index-item->number
        srfi-index-item->status
        srfi-index-item->title
        srfi-index-item->authors
        srfi-index-item->library-name
        srfi-index-item->see-also
        srfi-index-item->keywords
        srfi-index-item->draft-date
        srfi-index-item->done-date
        srfi-index-item->string
        definition?
        definition->signature
        definition->fragment
        definition->source
        definition->kind
        definition->identifier
        definition->string
    )

    (import
        (scheme base)
        (scheme file)
        (srfi 28)
        (myapp base)
    )

    (begin

        (define-record-type <srfi-index-item>
            (make-srfi-index-item
                number
                status
                title
                authors
                library-name
                see-also
                keywords
                draft-date
                done-date)
            srfi-index-item?
            (number srfi-index-item->number)
            (status srfi-index-item->status)
            (title srfi-index-item->title)
            (authors srfi-index-item->authors)
            (library-name srfi-index-item->library-name)
            (see-also srfi-index-item->see-also)
            (keywords srfi-index-item->keywords)
            (draft-date srfi-index-item->draft-date)
            (done-date srfi-index-item->done-date))

        (define srfi-index-item->string
            (lambda (item)
                (define template
                    (string-append
                        "#<srfi-index-item"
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
                    (srfi-index-item->number item)
                    (srfi-index-item->status item)
                    (srfi-index-item->title item)
                    (srfi-index-item->authors item)
                    (srfi-index-item->library-name item)
                    (srfi-index-item->see-also item)
                    (srfi-index-item->keywords item)
                    (srfi-index-item->draft-date item)
                    (srfi-index-item->done-date item))))

        (define load-srfi-index
            (lambda ()
                (define file-path
                    (format "~a/external/srfi-common/admin/srfi-data.scm" *root-dir*))
                (map
                    %datum->srfi-index-item
                    (call-with-input-file file-path read-all-from-port))))

        (define %datum->srfi-index-item
            (lambda (datum)
                (make-srfi-index-item
                    (alist-ref datum 'number cadr)
                    (alist-ref datum 'status cadr)
                    (alist-ref datum 'title cadr)
                    (alist-refs datum 'author cdr)
                    (alist-ref datum 'library-name cadr)
                    (alist-ref datum 'see-also cdr)
                    (alist-ref datum 'keywords cdr)
                    (alist-ref datum 'draft-date cadr)
                    (alist-ref datum 'done-date cadr))))

        (define-record-type <definition>
            (make-definition
                signature
                fragment
                source
                kind)
            definition?
            (signature definition->signature)
            (fragment definition->fragment)
            (source definition->source)
            (kind definition->kind))

        (define definition->identifier
            (lambda (definition)
                (let ((signature (definition->signature definition)))
                    (cond
                        ((atom? (car signature))
                            (car signature))
                        (else
                            (caar signature))))))

        (define definition->string
            (lambda (definition)
                (define template
                    (string-append
                        "#<definition"
                        " signature:~s"
                        " fragment:~s"
                        " source:~s"
                        " kind:~s"
                        ">"))
                (format
                    template
                    (definition->signature definition)
                    (definition->fragment definition)
                    (definition->source definition)
                    (definition->kind definition))))

        (define load-definitions
            (lambda ()
                (define file-path
                    (format "~a/external/srfi-common/index/signatures.scm" *root-dir*))
                (flatten
                    (map
                        %datum->definition
                        (call-with-input-file file-path read-all-from-port)))))

        (define %datum->definition
            (lambda (datum)
                (map
                    (lambda (signature)
                        (make-definition
                            signature
                            (alist-ref datum 'fragment cadr)
                            (alist-ref datum 'source cadr)
                            (alist-ref datum 'kind cadr)))
                    (alist-refs datum 'signature cdr))))

    )
)

