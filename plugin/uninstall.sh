#!/bin/sh
# User settings and photos are left alone.

# Remove the external executable without touching other data.
rm -f /usr/data/opencreator/sep-ai/sep_ai
rm -f /usr/data/opencreator/sep-ai/c/sep_ai
rm -f /usr/data/opencreator/sep-ai/webui
rmdir /usr/data/opencreator/sep-ai/c 2>/dev/null || true
rmdir /usr/data/opencreator/sep-ai 2>/dev/null || true
exit 0
