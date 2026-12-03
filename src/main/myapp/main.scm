(import
    (scheme base)
    (scheme process-context)
    (scheme write)
    (srfi 1)
    (srfi 28)
    (myapp scheme-index)
)

(define main
    (lambda ()
        (let* ((srfi-index (load-srfi-index))
               (definitions (load-definitions))
               (mappings (definitions->mappings definitions)))
            (for-each print-mapping mappings))
        0))

(define-record-type <mapping>
    (make-mapping library identifier)
    mapping?
    (library mapping->library)
    (identifier mapping->identifier))

(define equal-mapping?
    (lambda (mapping1 mapping2)
        (every
            (lambda (proc)
                (equal?
                    (proc mapping1)
                    (proc mapping2)))
            (list
                mapping->library
                mapping->identifier))))

(define mapping->list
    (lambda (mapping)
        (list
            (mapping->library mapping)
            (mapping->identifier mapping))))

(define definitions->mappings
    (lambda (definitions)
       ; TODO delete-duplicates を入れると非常に遅くなった
       (delete-duplicates
            (map definition->mapping definitions)
            equal-mapping?)))

(define definition->mapping
    (lambda (definition)
        (make-mapping
            (definition->source definition)
            (definition->identifier definition))))

(define print-mapping
    (lambda (mapping)
        (display
            (format
                "~s ~s~%"
                (mapping->identifier mapping)
                (mapping->library mapping)))))

(exit
    (main))

