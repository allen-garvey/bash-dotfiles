function python_venv() {
    if [ ! -d ".venv" ]; then
        python3 -m venv .venv;
    fi

    source .venv/bin/activate;
}

alias pip_install="pip install -r requirements.txt"