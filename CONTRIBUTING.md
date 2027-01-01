# Contributing

This project is finished, so no new features are planned. Issues are read, and small corrections are welcome as pull requests.

## Set up

Follow [Install](README.md#install) in the README. Full use needs Windows, a camera and Sphero Bolt robots.

## Check a change

The project has no automated tests. Before a pull request, run the same checks as the workflow:

```bash
python -m py_compile mask_finder.py brain-server/*.py controller-server/*.py
cd web-socket-server && npm ci && node --check server.js
```

Say in the pull request whether you tried the change with robots, and with which model.
