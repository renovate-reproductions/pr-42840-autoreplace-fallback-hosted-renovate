# Test fixture for renovate PR #42840 — Docker regression check.
#
# Standard Docker pin with replaceString set by the manager. Exercises the
# normal value+digest update path and should not regress after the fallback
# logic rewrite.

FROM nginx:1.25.0@sha256:b1f7437a6d0398a47a5d74a1e178ea6fff3ea692c9e41d19c2b3f7ce52cdb371 AS web
