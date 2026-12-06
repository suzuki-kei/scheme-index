(import
    (scheme base)
    (scheme process-context)
    (scheme write)
    (srfi 1)
    (srfi 28)
    (srfi 128)
    (myapp base)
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

(define mapping->list
    (lambda (mapping)
        (map
            (lambda (getter)
                (getter mapping))
            (list
                mapping->library
                mapping->identifier))))

(define mapping=?
    (lambda (mapping1 mapping2)
        (equal?
            (mapping->list mapping1)
            (mapping->list mapping2))))

(define mapping-hash
    (lambda (mapping)
        (default-hash
            (mapping->list mapping))))

(define mapping-comparator
    (make-comparator mapping?  mapping=?  #f mapping-hash))

(define definitions->mappings
    (lambda (definitions)
       (unique
            mapping-comparator
            (map definition->mapping definitions))))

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

