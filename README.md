> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).

# How To Run JupyterLab

**install-jupyterlab.sh** installs JupyterLab on HarmonyOS PC in its own virtual environment, optionally with numpy, pandas and matplotlib, and adds a `jlab` command that starts it. **demo.ipynb** is a notebook that uses numpy, pandas and matplotlib.

# Preview

<div>
  <img src="screenshots/1.jpeg" width="24%">
  <img src="screenshots/2.jpeg" width="24%">
</div>

# Use Cases

- Install JupyterLab in `~/.jupyter-venv` with one command.
- Add numpy, pandas and matplotlib with `--with-science` (matplotlib is built from source; the script installs ninja and GNU patch for it).
- Start JupyterLab with `~/.jupyter-venv/bin/jlab` and open it in the browser.
- Run a notebook with a numpy array, a pandas table and a matplotlib chart.

# Tech Stack

- **Language**: Python 3.14 (Harmonybrew), POSIX shell
- **Tools**: HiShell, Harmonybrew, pip, browser
- **Libraries**:
  - JupyterLab 4.6.5, numpy 2.5.4, pandas 3.1.1, matplotlib 3.11.2

# Directory Structure

```text
how-to-run-jupyterlab/
├── install-jupyterlab.sh   # creates ~/.jupyter-venv, installs JupyterLab, adds the jlab command
├── demo.ipynb              # notebook: system info, numpy, pandas, matplotlib
├── screenshots/            # images for this README
├── LICENSE
└── README.md
```

Run it in HiShell:

```bash
sh install-jupyterlab.sh --with-science
~/.jupyter-venv/bin/jlab
```

`jlab` prints a URL with a token, for example `http://127.0.0.1:8888/lab?token=...`. Copy it into the browser. Open `demo.ipynb` and run all cells.

`jlab` sets `JUPYTER_ALLOW_INSECURE_WRITES=1`. Without it, JupyterLab stops with `Permissions assignment failed for secure file ... Got '0o660' instead of '0o0600'`, because the home folder ignores `chmod`.

The screenshots show `demo.ipynb` after it was run on our test PC: Python 3.14.7, numpy 2.5.4, a pandas table and a matplotlib chart.

# Constraints and Restrictions

## Supported Devices

- HarmonyOS PC (tested on HUAWEI MateBook, HarmonyOS 7.0.0) with Harmonybrew and Harmonybrew Python 3.14
- Don't upgrade pip in `~/.jupyter-venv`: the pip from PyPI doesn't sign native files, and packages like numpy then fail with `Permission denied`.

# License

**How To Run JupyterLab** is distributed under the terms of the MIT License.
See the [LICENSE](./LICENSE) for more information.
