from pydantic import BaseModel
import os


class Settings(BaseModel):
    host: str = os.getenv("HOST", "0.0.0.0")
    port: int = int(os.getenv("PORT", "8080"))
    auth_token: str = os.getenv("AUTH_TOKEN", "dev-token")
    default_voice: str = os.getenv("DEFAULT_VOICE", "NATF2")


settings = Settings()
