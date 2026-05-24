import asyncio
from sqlalchemy.ext.asyncio import create_async_engine, AsyncSession
from sqlalchemy.orm import sessionmaker
from sqlalchemy import select
from app.models.user import User
from app.models.restaurant_partner import RestaurantPartner
from app.models.restaurant import Restaurant

DATABASE_URL = "postgresql+asyncpg://zomato_user:zomato_pass@localhost:5432/zomato_db"

async def fix():
    engine = create_async_engine(DATABASE_URL)
    async_session = sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)
    
    async with async_session() as session:
        # Get all users
        users = (await session.execute(select(User))).scalars().all()
        for u in users:
            print(f"User: {u.phone}, Role: {u.role}, RestStatus: {u.restaurant_status}")
            
            # Fix RESTAURANT_PARTNER
            if u.role == 'RESTAURANT_PARTNER':
                u.restaurant_status = 'DOCS_APPROVED'
                
                # Check if they have a RestaurantPartner record
                partner = (await session.execute(
                    select(RestaurantPartner).where(RestaurantPartner.user_id == u.id)
                )).scalar_one_or_none()
                
                if not partner:
                    print(f"Creating RestaurantPartner for {u.phone}")
                    # Find their restaurant
                    rest = (await session.execute(
                        select(Restaurant).where(Restaurant.owner_id == u.id)
                    )).scalars().first()
                    
                    if rest:
                        new_partner = RestaurantPartner(
                            user_id=u.id,
                            restaurant_id=rest.id,
                            fssai_number="12345678901234"
                        )
                        session.add(new_partner)
                    else:
                        print(f"No Restaurant found for owner {u.phone}")
        
        await session.commit()
        print("Fixed users!")

if __name__ == "__main__":
    asyncio.run(fix())
