(define-library (myapp scheme-index r7rs-small-index)

    (export
        make-r7rs-small-library
        r7rs-small-library?
        r7rs-small-library->name
        r7rs-small-library->title
        r7rs-small-library->string
        load-r7rs-small-library-index
        make-r7rs-small-library-item
        r7rs-small-library-item?
        r7rs-small-library-item->library
        r7rs-small-library-item->name
        r7rs-small-library-item->string
        load-r7rs-small-library-item-index
        )

    (import
        (scheme base)
        (scheme file)
        (srfi 28)
        (myapp base)
    )

    (begin

        ;;
        ;; R7RS ライブラリを表すレコード型.
        ;;
        (define-record-type <r7rs-small-library>
            (make-r7rs-small-library name title)
            r7rs-small-library?
            (name r7rs-small-library->name)
            (title r7rs-small-library->title))

        (define r7rs-small-library->string
            (lambda (library)
                (define template
                    (string-append
                        "#<r7rs-small-library"
                        " number:~s"
                        " title:~s"
                        ">"))
                (format
                    template
                    (r7rs-small-library->name library)
                    (r7rs-small-library->title library))))

        (define load-r7rs-small-library-index
            (lambda ()
                (define file-path
                    (format "~a/src/main/myapp/scheme-index/r7rs-small-index.data" *root-dir*))
                (map
                    %datum->library
                    (call-with-input-file file-path read-all-from-port))))

        (define %datum->library
            (lambda (datum)
                (make-r7rs-small-library
                    (alist-ref datum 'name cdr)
                    (alist-ref datum 'title cdr))))

        ;;
        ;; R7RS ライブラリが提供する識別子を表すレコード型.
        ;;
        (define-record-type <r7rs-small-library-item>
            (make-r7rs-small-library-item
                library
                name)
            r7rs-small-library-item?
            (library r7rs-small-library-item->library)
            (name r7rs-small-library-item->name))

        (define r7rs-small-library-item->string
            (lambda (item)
                (define template
                    (string-append
                        "#<r7rs-small-library-item"
                        " library:~s"
                        " name:~s"
                        ">"))
                (format
                    template
                    (r7rs-small-library-item->name item)
                    (r7rs-small-library-item->title item))))

        (define load-r7rs-small-library-item-index
            (lambda ()
                (define file-path
                    (format "~a/src/main/myapp/scheme-index/r7rs-small-index.data" *root-dir*))
                (flatten
                    (map
                        %datum->library-items
                        (call-with-input-file file-path read-all-from-port)))))

        (define %datum->library-items
            (lambda (datum)
                (map
                    (let ((library (alist-ref datum 'name cdr)))
                        (lambda (name)
                            (make-r7rs-small-library-item
                                library
                                name)))
                    (alist-ref datum 'items cdr))))

    )
)

