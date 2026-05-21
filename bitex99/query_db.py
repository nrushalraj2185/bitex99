import asyncio
import os
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy import text

async def query_db():
    db_url = os.environ.get("DATABASE_URL", "postgresql+asyncpg://postgres:1234567890@localhost:5432/bitex")
    engine = create_async_engine(db_url)
    async with engine.connect() as conn:
        print("--- USERS ---")
        result = await conn.execute(text("SELECT id, name, phone, role, restaurant_status, partner_status FROM users"))
        for row in result.fetchall():
            print(row)
        
        print("\n--- RESTAURANTS ---")
        result = await conn.execute(text("SELECT id, name, phone, is_open FROM restaurants"))
        for row in result.fetchall():
            print(row)

        print("\n--- RESTAURANT PARTNERS ---")
        result = await conn.execute(text("SELECT id, user_id, restaurant_id, owner_name FROM restaurant_partners"))
        for row in result.fetchall():
            print(row)

        print("\n--- DELIVERY PARTNERS ---")
        result = await conn.execute(text("SELECT id, user_id, name, vehicle_type, kyc_status FROM delivery_partners"))
        for row in result.fetchall():
            print(row)
            
    await engine.dispose()

if __name__ == '__main__':
    asyncio.run(query_db())
