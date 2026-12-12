"""Moteur et sessions SQLAlchemy.

À implémenter (lot L1) :
- engine = create_engine(settings.database_url, pool_pre_ping=True)
- SessionLocal = sessionmaker(...)
- Pour Vercel (serverless) : pool réduit / NullPool + pooler Supabase.
"""
