#!/usr/bin/env bash
# note-slow.sh — retired in Tier 1 of the render pipeline redesign (2026-06-13).
# Rendering notices are now injected synchronously by _injectRenderingNotice()
# in main.js, before any async fetch begins.  This script exits silently so that
# any existing {{test: note-slow}} blocks in notes become no-ops.
exit 0
