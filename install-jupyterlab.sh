#!/bin/sh
# install-jupyterlab.sh - JupyterLab on HarmonyOS PC (Harmonybrew Python 3.14)
#
# Usage:
#   sh install-jupyterlab.sh                  # JupyterLab only
#   sh install-jupyterlab.sh --with-science   # + numpy, pandas, matplotlib
#
# Then start it with:  ~/.jupyter-venv/bin/jlab
#
# Environment overrides: PYTHON (interpreter), JUPYTER_VENV (venv folder)

set -e

PY="${PYTHON:-$HOME/.harmonybrew/bin/python3}"
VENV="${JUPYTER_VENV:-$HOME/.jupyter-venv}"
BREW="$HOME/.harmonybrew/bin/brew"
SCIENCE=0
[ "$1" = "--with-science" ] && SCIENCE=1

step() { echo; echo "==> $*"; }

# 1. Python ---------------------------------------------------------------
step "Checking Python"
if [ ! -x "$PY" ]; then
    echo "Harmonybrew Python was not found at: $PY"
    echo "Install it first:  brew install python@3.14"
    exit 1
fi
"$PY" -c 'import sys; print("Python", sys.version.split()[0], "at", sys.executable)'

# 2. Virtual environment ----------------------------------------------------
step "Creating virtual environment: $VENV"
if [ -x "$VENV/bin/python" ]; then
    echo "Already exists, reusing it."
else
    "$PY" -m venv "$VENV"
fi
VPY="$VENV/bin/python"
# Do NOT upgrade pip here: the pip that comes with Harmonybrew Python signs
# downloaded native libraries (.so) after install. Plain pip from PyPI does not.

# 3. JupyterLab -------------------------------------------------------------
step "Installing JupyterLab (a few minutes)"
"$VPY" -m pip install jupyterlab

# 4. Optional science stack -------------------------------------------------
if [ "$SCIENCE" = 1 ]; then
    step "Installing numpy, pandas, matplotlib"
    # matplotlib has no ready-made wheel for this platform and is built from
    # source. Its build needs GNU patch; the system 'patch' (toybox) fails.
    if ! patch --version 2>/dev/null | grep -q "GNU patch"; then
        echo "GNU patch not found, installing it with Harmonybrew..."
        "$BREW" install gpatch
    fi
    # It also needs ninja. Without it, meson-python downloads an unsigned
    # ninja into the build environment, and the build stops.
    if ! command -v ninja >/dev/null 2>&1; then
        echo "ninja not found, installing it with Harmonybrew..."
        "$BREW" install ninja
    fi
    "$VPY" -m pip install numpy pandas matplotlib
fi

# 5. Clean up empty files left by an earlier failed start ------------------
RUNTIME="$HOME/.local/share/jupyter/runtime"
if [ -d "$RUNTIME" ]; then
    for f in "$RUNTIME"/*; do
        [ -f "$f" ] && [ ! -s "$f" ] && rm -f "$f" && echo "Removed empty $f"
    done
fi

# 6. Start command ----------------------------------------------------------
step "Creating start command: $VENV/bin/jlab"
cat > "$VENV/bin/jlab" <<EOF
#!/bin/sh
# Start JupyterLab. Optional argument: the folder to open (default: home).
# HarmonyOS ignores 0600 file permissions in the home folder, so Jupyter's
# "secure write" check must be turned off or the server stops at startup.
export JUPYTER_ALLOW_INSECURE_WRITES=1
cd "\${1:-\$HOME}" || exit 1
exec "$VENV/bin/jupyter" lab --no-browser --ip=127.0.0.1 --port="\${JUPYTER_PORT:-8888}"
EOF
chmod +x "$VENV/bin/jlab"

# 7. Check ------------------------------------------------------------------
step "Checking the installation"
"$VPY" -c 'import jupyterlab, zmq, tornado; print("jupyterlab", jupyterlab.__version__, "| pyzmq", zmq.__version__, "| tornado", tornado.version)'
if [ "$SCIENCE" = 1 ]; then
    "$VPY" -c 'import numpy, pandas, matplotlib; print("numpy", numpy.__version__, "| pandas", pandas.__version__, "| matplotlib", matplotlib.__version__)'
fi

echo
echo "Done. Start JupyterLab with:"
echo "    $VENV/bin/jlab"
echo "Then open the http://127.0.0.1:8888/lab?token=... link it prints in your browser."
echo "Stop it with Ctrl+C."
