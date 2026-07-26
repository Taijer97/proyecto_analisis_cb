import os
from dotenv import load_dotenv

load_dotenv()

class Settings:
    PROJECT_NAME: str = "Cooperativa CB Credit System API"
    API_V1_STR: str = "/api/v1"
    
    # DB Configuration
    DATABASE_URL: str = os.getenv(
        "DATABASE_URL", 
        "mysql+aiomysql://taijer97:Kevin2021.@100.116.47.110:3306/system_cb"
    )
    
    # Cooperativa CB Credit API
    CREDITS_API_URL: str = os.getenv(
        "CREDITS_API_URL", 
        "https://gnsis-api.jamuywasi.com/api/credito/"
    )
    
    # JWT Auth Configuration
    JWT_SECRET: str = os.getenv("JWT_SECRET", "super-secret-key-change-in-production")
    JWT_ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "1440"))
    
    # Redis
    REDIS_HOST: str = os.getenv("REDIS_HOST", "localhost")
    REDIS_PORT: int = int(os.getenv("REDIS_PORT", "6379"))

settings = Settings()
