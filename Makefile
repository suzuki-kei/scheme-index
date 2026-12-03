
export ROOT_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

.DEFAULT_GOAL := run

.PHONY: run
run:
	@gosh -r7 -I"$(ROOT_DIR)src/main" "$(ROOT_DIR)src/main/myapp/main.scm"

