include $(INI_HOME)/common.mk

# Publish a post from _posts/staging: check, preview in the browser, ask,
# then commit + push and move the draft to _posts/staging/completed.
# Use `make post DRAFT=<file>.md` when staging holds more than one draft.
post:
	DRAFT=$(DRAFT) ./_bin/staged_post.sh

.PHONY: post
