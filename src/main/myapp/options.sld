;;
;; アプリケーションのオプションに関する機能を提供するライブラリ.
;;
;; 通常はコマンドライン引数の解析結果がアプリケーションのオプションとなる.
;;
(define-library (myapp options)

    ; NOTE 必要性がないため set 系の手続きは公開しない.
    (export
        make-options
        options?
        options->help?
        options->list?
        options->list-keyword
        options->generate-imports?
        options->generate-imports-input-file
        options->search-library?
        options->search-library-keyword
        options->string
        string->options
    )

    (import
        (scheme base)
        (srfi 8)
        (srfi 28)
        (srfi 37)
        (srfi 193)
    )

    (begin

        ;;
        ;; アプリケーションのオプションを表すレコード型.
        ;;
        ;; コマンドライン引数の解析結果を保持するための型.
        ;;
        (define-record-type <options>
            (make-options
                help?
                list?
                list-keyword
                generate-imports?
                generate-imports-input-file
                search-library?
                search-library-keyword)
            options?
            (help?
                options->help?
                %set-options-help!)
            (list?
                options->list?
                %set-options-list!)
            (list-keyword
                options->list-keyword
                %set-options-list-keyword!)
            (generate-imports?
                options->generate-imports?
                %set-options-generate-imports!)
            (generate-imports-input-file
                options->generate-imports-input-file
                %set-options-generate-imports-input-file!)
            (search-library?
                options->search-library?
                %set-options-search-library!)
            (search-library-keyword
                options->search-library-keyword
                %set-options-search-library-keyword!))

        (define options->string
            (lambda (options)
                (define template
                    (string-append
                        "#<options"
                        " help?:~s"
                        " list?:~s"
                        " list-keyword:~s"
                        " generate-imports?:~s"
                        " generate-imports-input-file:~s"
                        " search-library?:~s"
                        " search-library-keyword:~s"
                        ">"))
                (format
                    template
                    (options->help? options)
                    (options->list? options)
                    (options->list-keyword options)
                    (options->generate-imports? options)
                    (options->generate-imports-input-file options)
                    (options->search-library? options)
                    (options->search-library-keyword options))))

        ; TODO "scheme-index KEYWORD" 形式に対応する
        ; TODO error で終了せずに呼び出し元にエラー情報を返すように変更する
        (define string->options
            (lambda (string)
                (receive
                    (options previous-name)
                    (args-fold
                        ; args
                        string
                        ; options
                        (list
                            (option '(#\h "help") #f #f
                                (lambda (opt name arg options previous-name)
                                    (%set-options-help! options #t)
                                    (values options name)))
                            (option '(#\l "list") #f #t
                                (lambda (opt name arg options previous-name)
                                    (%set-options-list! options #t)
                                    (%set-options-list-keyword! options arg)
                                    (values options name)))
                            (option '(#\g "generate-imports") #f #t
                                (lambda (opt name arg options previous-name)
                                    (%set-options-generate-imports! options #t)
                                    (%set-options-generate-imports-input-file! options arg)
                                    (values options name)))
                            (option '(#\s "search-library") #f #t
                                (lambda (opt name arg options previous-name)
                                    (%set-options-search-library! options #t)
                                    (%set-options-search-library-keyword! options arg)
                                    (values options name))))
                        ; unrecognized-option-proc
                        (lambda (opt name arg options previous-name)
                            (error "invalid option" name arg))
                        ; operand-proc
                        (lambda (arg options previous-name)
                            (cond
                                ((equal? previous-name #\l)
                                    (%set-options-list-keyword! options arg))
                                ((equal? previous-name "list")
                                    (%set-options-list-keyword! options arg))
                                ((equal? previous-name #\g)
                                    (%set-options-generate-imports-input-file! options arg))
                                ((equal? previous-name "generate-imports")
                                    (%set-options-generate-imports-input-file! options arg))
                                ((equal? previous-name #\s)
                                    (%set-options-search-library-keyword! options arg))
                                ((equal? previous-name "search-library")
                                    (%set-options-search-library-keyword! options arg))
                                (else
                                    (error "invalid operand" arg)))
                            (values options ""))
                        ; seeds
                        (make-options #f #f #f #f #f #f #f)
                        #f)
                    options)))

    )
)

