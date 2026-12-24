#!/usr/bin/env bash

script_dir=$(dirname "$(realpath "$0")")
exec "$script_dir/../../scripts/desktop-theme" status --json
