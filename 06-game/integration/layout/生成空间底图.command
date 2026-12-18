#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
exec bash ./开始探索.command --headless --script res://integration/layout/build.gd
