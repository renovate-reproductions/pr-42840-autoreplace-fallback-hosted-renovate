# Test fixture for renovate PR #42840 — Docker regression check.
#
# Standard Docker pin with replaceString set by the manager. Exercises the
# normal value+digest update path and should not regress after the fallback
# logic rewrite.

FROM nginx:1.31.0@sha256:2f23d90e8640913ec33eed833e42c9d113fc3712c7cbc1bcc10dc16c22da7d79 AS web
