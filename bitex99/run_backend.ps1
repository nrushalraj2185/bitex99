$ErrorActionPreference = "Stop"

$Python = "python"
$BackendRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $BackendRoot

& $Python -m pip install -r requirements.txt

docker-compose up -d postgres redis

& $Python -m alembic upgrade head
& $Python seed.py
& $Python -m uvicorn app.main:app --reload --port 8000
