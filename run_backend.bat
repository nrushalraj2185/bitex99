@echo off
rem Activate the virtual environment
call .\.venv\Scripts\activate.bat

rem Add the inner package directory to PYTHONPATH so "app" imports resolve
set "PYTHONPATH=%CD%\\bitex99"

rem Start the FastAPI server (use full import path)
uvicorn bitex99.app.main:app --reload --host 0.0.0.0 --port 8000
