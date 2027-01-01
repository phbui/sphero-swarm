@echo off
echo Starting the color mask tool and the controller server...

:: Activate the brain server environment and run mask_finder.py
start cmd /k "cd /d %~dp0 && brain-server\venv\Scripts\activate && python mask_finder.py"

:: Change directory to the Python server folder, activate venv, and run receiver.py
start cmd /k "cd /d %~dp0controller-server && venv\Scripts\activate && python receiver.py"

echo Servers are running in separate windows.