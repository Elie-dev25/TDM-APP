"""Configuration lue depuis les variables d'environnement (.env)."""
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    app_env: str = "development"
    app_name: str = "TDM API"
    database_url: str = "postgresql+psycopg://tdm:tdm@localhost:5432/tdm"
    jwt_secret: str = "change-me"
    jwt_expire_minutes: int = 480
    cors_origins: list[str] = ["http://localhost:3000"]

    storage_backend: str = "local"  # local | supabase
    storage_local_dir: str = "./storage"


settings = Settings()
