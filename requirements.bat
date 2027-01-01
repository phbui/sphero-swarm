@echo off
echo Installing requirements for the Python servers and the Node server...

:: Create the virtual environment of the Python server and install its packages
start cmd /k "cd /d %~dp0brain-server && python -m venv venv && venv\Scripts\activate && pip install -r requirements.txt"

:: Create the virtual environment of the Python server and install its packages
start cmd /k "cd /d %~dp0controller-server && python -m venv venv && venv\Scripts\activate && pip install -r requirements.txt"

:: Install the packages of the Node server
start cmd /k "cd /d %~dp0web-socket-server && npm ci"

echo The installation runs in three separate windows.