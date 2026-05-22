python -m venv env
& .\env\Scripts\python.exe -m pip install -r requirements.txt
docker-compose up -d postgres redis
& .\env\Scripts\alembic.exe upgrade head
& .\env\Scripts\python.exe seed.py
& .\env\Scripts\uvicorn.exe app.main:app --reload --port 8000
