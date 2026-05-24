import asyncio
from sqlalchemy.ext.asyncio import create_async_engine, AsyncSession
from sqlalchemy.orm import sessionmaker
from app.models import User, Restaurant, MenuItem
import uuid

DATABASE_URL = "postgresql+asyncpg://zomato_user:zomato_pass@localhost:5432/zomato_db"

async def seed():
    engine = create_async_engine(DATABASE_URL)
    async_session = sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)
    
    async with async_session() as session:
        # 1. Create a Restaurant Owner
        owner_id = uuid.uuid4()
        owner = User(
            id=owner_id,
            phone="9999999999",
            name="Test Restaurant Owner",
            role="RESTAURANT_PARTNER",
            is_active=True,
            is_verified=True,
            restaurant_status="APPROVED"
        )
        session.add(owner)
        
        # 2. Create the Restaurant
        restaurant_id = uuid.uuid4()
        restaurant = Restaurant(
            id=restaurant_id,
            owner_id=owner_id,
            shop_name="BiteX99 Premium Foods",
            owner_name="Test Restaurant Owner",
            phone="9999999999",
            email="owner@bitex99.in",
            town="KR Nagar",
            address="123 Main St, KR Nagar",
            cuisine_type="South Indian, Biryani, Fast Food",
            fssai_number="12345678901234",
            is_open=True,
            status="APPROVED",
            restaurant_image_url="https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?q=80&w=600&auto=format&fit=crop"
        )
        session.add(restaurant)
        
        # 3. Create Menu Items
        items = [
            MenuItem(
                id=uuid.uuid4(),
                restaurant_id=restaurant_id,
                name="Special Chicken Biryani",
                description="Delicious aromatic biryani with tender chicken pieces.",
                price=250.0,
                is_veg=False,
                category="Biryani",
                is_available=True,
                image_url="https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?q=80&w=600&auto=format&fit=crop"
            ),
            MenuItem(
                id=uuid.uuid4(),
                restaurant_id=restaurant_id,
                name="Paneer Butter Masala",
                description="Rich and creamy paneer curry.",
                price=180.0,
                is_veg=True,
                category="Meals",
                is_available=True,
                image_url="https://images.unsplash.com/photo-1668236543090-82eba5ee5976?q=80&w=600&auto=format&fit=crop"
            )
        ]
        session.add_all(items)
        
        # 4. Create a Delivery Agent
        agent_id = uuid.uuid4()
        agent = User(
            id=agent_id,
            phone="8888888888",
            name="Test Delivery Agent",
            role="DELIVERY_PARTNER",
            is_active=True,
            is_verified=True,
            partner_status="APPROVED"
        )
        session.add(agent)
        
        await session.commit()
        print(f"Seeded successfully! Restaurant ID: {restaurant_id}")

if __name__ == "__main__":
    asyncio.run(seed())
