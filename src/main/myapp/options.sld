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
        options->find?
        options->find-keyword
        options->list?
        options->list-keyword
        options->reverse?
        options->generate-imports?
        options->generate-imports-file
        options->string
        args->options
        get-command-line-options
    )

    (import
        (scheme base)
        (srfi 1)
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
                find?
                find-keyword
                list?
                list-keyword
                reverse?
                generate-imports?
                generate-imports-file)
            options?
            (help?
                options->help?
                %set-options-help!)
            (find?
                options->find?
                %set-options-find!)
            (find-keyword
                options->find-keyword
                %set-options-find-keyword!)
            (list?
                options->list?
                %set-options-list!)
            (list-keyword
                options->list-keyword
                %set-options-list-keyword!)
            (reverse?
                options->reverse?
                %set-options-reverse!)
            (generate-imports?
                options->generate-imports?
                %set-options-generate-imports!)
            (generate-imports-file
                options->generate-imports-file
                %set-options-generate-imports-file!))

        (define options->string
            (lambda (options)
                (define template
                    (string-append
                        "#<options"
                        " help?:~s"
                        " find?:~s"
                        " find-keyword:~s"
                        " list?:~s"
                        " list-keyword:~s"
                        " reverse?:~s"
                        " generate-imports?:~s"
                        " generate-imports-file:~s"
                        ">"))
                (format
                    template
                    (options->help? options)
                    (options->find? options)
                    (options->find-keyword options)
                    (options->list? options)
                    (options->list-keyword options)
                    (options->reverse? options)
                    (options->generate-imports? options)
                    (options->generate-imports-file options))))

        (define get-command-line-options
            (lambda ()
                (args->options
                    (cdr (command-line)))))

        ; TODO "scheme-index KEYWORD" 形式に対応する
        (define args->options
            (lambda (args)
                (define %srfi-193-options
                    (list
                        (option '(#\h "help") #f #f
                            (lambda (opt name arg options previous-name)
                                (%set-options-help! options #t)
                                (values options name)))
                        (option '(#\f "find") #t #f
                            (lambda (opt name arg options previous-name)
                                (%set-options-find! options #t)
                                (if arg
                                    (%set-options-find-keyword! options arg))
                                (values options name)))
                        (option '(#\l "list") #f #t
                            (lambda (opt name arg options previous-name)
                                (%set-options-list! options #t)
                                (if arg
                                    (%set-options-list-keyword! options arg))
                                (values options name)))
                        (option '(#\r "reverse") #f #f
                            (lambda (opt name arg options previous-name)
                                (%set-options-reverse! options #t)
                                (values options name)))
                        (option '(#\g "generate-imports") #f #t
                            (lambda (opt name arg options previous-name)
                                (%set-options-generate-imports! options #t)
                                (if arg
                                    (%set-options-generate-imports-file! options arg))
                                (values options name)))))
                (define unrecognized-option-proc
                    (lambda (opt name arg options previous-name)
                        (error "invalid option" name arg)))
                (define operand-proc
                    (lambda (arg options previous-name)
                        ; "OPTION VALUE" 形式を処理する
                        (cond
                            ((or (equal? previous-name #\l)
                                 (equal? previous-name "list"))
                                (%set-options-list-keyword! options arg))
                            ((or (equal? previous-name #\g)
                                 (equal? previous-name "generate-imports"))
                                (%set-options-generate-imports-file! options arg))
                            (else
                                (error "invalid operand" arg)))
                        (values options "")))
                (define initial-options
                    (make-options
                        ; help?
                        #f
                        ; find?
                        #f
                        ; find-keyword
                        #f
                        ; list?
                        #f
                        ; list-keyword
                        ""
                        ; reverse?
                        #f
                        ; generate-imports?
                        #f
                        ; generate-imports-file
                        #f))
                (define initial-previous-name
                    #f)
                (define validate
                    (lambda (options)
                        (define has-duplicate-exclusive-options?
                            (>
                                (length
                                    (filter
                                        (lambda (value)
                                            (equal? value #t))
                                        (list
                                            (options->find? options)
                                            (options->list? options)
                                            (options->generate-imports? options))))
                                1))
                        (define has-required-option-values?
                            (not
                                (and (options->find? options)
                                     (equal? (options->find-keyword options) #f))))
                        (cond
                            (has-duplicate-exclusive-options?
                                (values #f "--find, --list, --generate-imports はいずれか 1 つしか指定できません"))
                            ((not has-required-option-values?)
                                (values #f "--find の値を指定してください"))
                            (else
                                (values options #f)))))
                (receive
                    (options previous-name)
                    (args-fold
                        args
                        %srfi-193-options
                        unrecognized-option-proc
                        operand-proc
                        initial-options
                        initial-previous-name)
                    (validate options))))

    )
)

