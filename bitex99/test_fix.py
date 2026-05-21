import asyncio
from sqlalchemy.ext.asyncio import create_async_engine, AsyncSession
from sqlalchemy.orm import sessionmaker
from app.routers.flutter_api import _resolve_restaurant, _resolve_user

async def test():
    engine = create_async_engine("postgresql+asyncpg://zomato_user:zomato_pass@postgres:5432/zomato_db")
    async_session = sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)
    
    async with async_session() as db:
        print("Testing restaurant lookup by user phone '+911234567890'...")
        try:
            r = await _resolve_restaurant(db, "+911234567890")
            print(f"Success! Found restaurant: {r.name} (ID: {r.id}, Phone: {r.phone})")
        except Exception as e:
            print(f"Failed: {e}")

        print("\nTesting agent lookup by user phone '+917795193686'...")
        try:
            u = await _resolve_user(db, "+917795193686")
            print(f"Success! Found agent user: {u.name} (ID: {u.id}, Phone: {u.phone})")
        except Exception as e:
            print(f"Failed: {e}")
            
    await engine.dispose()

if __name__ == '__main__':
    asyncio.run(test())
