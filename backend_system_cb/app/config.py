import os
from dotenv import load_dotenv

load_dotenv()

class Settings:
    PROJECT_NAME: str = "Cooperativa CB Credit System API"
    API_V1_STR: str = "/api/v1"
    
    # DB Configuration
    DATABASE_URL: str = os.getenv(
        "DATABASE_URL", 
        load_dotenv("DATABASE_URL")
    )
    
    # Cooperativa CB Credit API
    CREDITS_API_URL: str = os.getenv(
        "CREDITS_API_URL", 
        "https://gnsis-api.jamuywasi.com/api/creditos/"
    )
    GNSIS_API_KEY: str = os.getenv(
        "GNSIS_API_KEY",
        "8598a641a090cf8cb71b2e5a918e9adf"
    )
    
    # JWT Auth Configuration
    JWT_SECRET: str = os.getenv("JWT_SECRET", "")
    JWT_ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "1440"))
    
    # Redis
    REDIS_HOST: str = os.getenv("REDIS_HOST", "localhost")
    REDIS_PORT: int = int(os.getenv("REDIS_PORT", "6379"))

settings = Settings()

if not settings.JWT_SECRET or settings.JWT_SECRET == "super-secret-key-change-in-production" or len(settings.JWT_SECRET) < 16:
    raise RuntimeError(
        "JWT_SECRET no está configurado o es inseguro. Define en .env un valor aleatorio largo, "
        "por ejemplo: python -c \"import secrets; print(secrets.token_urlsafe(48))\""
    )
