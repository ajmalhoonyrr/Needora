from functools import lru_cache

from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    app_env: str = "development"
    app_secret: str = "dev-only-secret-change-this-in-the-env-file"
    cors_origins: str = "http://localhost:3000"
    log_level: str = "INFO"

    # sqlite is fine for local work, Supabase Postgres for staging/production
    database_url: str = "sqlite:///./needora_dev.db"

    # "dev" = our own OTP + JWT (code is logged, 1234 works in development)
    # "supabase" = verify Supabase access tokens
    auth_mode: str = "dev"
    access_token_minutes: int = 60 * 24 * 7
    otp_dev_code: str = "1234"
    otp_cooldown_seconds: int = 30
    otp_per_hour: int = 5

    supabase_url: str = ""
    supabase_anon_key: str = ""
    supabase_service_role_key: str = ""
    supabase_jwt_secret: str = ""

    # "local" saves files under ./storage, "supabase" uses Supabase Storage buckets
    storage_mode: str = "local"
    public_base_url: str = "http://localhost:8000"
    max_upload_mb: int = 10

    fcm_project_id: str = ""
    fcm_service_account_file: str = ""

    # optional: better follow-up questions. The category classifier works without it
    gemini_api_key: str = ""
    gemini_model: str = "gemini-3.1-flash-lite"

    # "" = cash only, "test" = practice checkout page, "safepay" = hosted Safepay checkout
    payment_provider: str = ""
    payment_mode: str = "sandbox"
    payment_public_key: str = ""
    payment_secret_key: str = ""
    payment_webhook_secret: str = ""

    @field_validator("database_url")
    @classmethod
    def _use_psycopg(cls, url: str) -> str:
        # Railway and Supabase give postgres:// or postgresql://, SQLAlchemy needs the driver name
        for prefix in ("postgres://", "postgresql://"):
            if url.startswith(prefix):
                return "postgresql+psycopg://" + url[len(prefix):]
        return url

    @property
    def cors_list(self) -> list[str]:
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]

    @property
    def is_dev(self) -> bool:
        return self.app_env == "development"


@lru_cache
def get_settings() -> Settings:
    return Settings()


settings = get_settings()
