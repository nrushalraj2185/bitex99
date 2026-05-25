$ErrorActionPreference = "Stop"

$Python = "python"
$BackendRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $BackendRoot

& $Python -m pip install -r requirements.txt

docker-compose up -d postgres redis
& .\env\Scripts\alembic.exe upgrade head
& .\env\Scripts\python.exe seed_local.py
& .\env\Scripts\uvicorn.exe app.main:app --host 0.0.0.0 --reload --port 8000
