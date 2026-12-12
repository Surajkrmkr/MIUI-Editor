#!/bin/sh
# One-time setup for `theme depth` / the make_depth tool: a private Python
# environment in ~/.theme-cli/depth-venv. The isnet-general-use.onnx model goes
# in the designer's root folder (or ~/.theme-cli/, or $THEME_DEPTH_MODEL).
set -e
VENV="$HOME/.theme-cli/depth-venv"
python3 -m venv "$VENV"
"$VENV/bin/pip" install --quiet numpy pillow onnxruntime
echo "ready: $VENV/bin/python"
