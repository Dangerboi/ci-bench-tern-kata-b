---
type: Architecture Decision Record
title: "The release version comes from plugin.toml"
description: "A release is built only when plugin.toml names the tag's version, so the archives and the manifest never disagree."
status: stable
---

# The release version comes from plugin.toml

The archives carry the manifest, so the manifest is the one place that names the version a release has.

## Decisions

- `scripts/release.sh` stops when `plugin.toml` names another version than the tag.
