
import os
from pathlib import Path
from dotenv import load_dotenv


# Locate the main project folder
PROJECT_ROOT = Path(__file__).resolve().parent.parent

# Load environment variables from the project root
load_dotenv(PROJECT_ROOT / ".env")


def get_config():
    """Read and validate database configuration."""

    config = {
        "source": {
            "host": os.getenv("SOURCE_DB_HOST"),
            "port": os.getenv("SOURCE_DB_PORT", "5432"),
            "database": os.getenv("SOURCE_DB_NAME"),
            "username": os.getenv("SOURCE_DB_USER"),
            "password": os.getenv("SOURCE_DB_PASSWORD"),
            "schema": os.getenv("SOURCE_DB_SCHEMA", "shop"),
        },
        "target": {
            "host": os.getenv("TARGET_DB_HOST"),
            "port": os.getenv("TARGET_DB_PORT", "5432"),
            "database": os.getenv("TARGET_DB_NAME"),
            "username": os.getenv("TARGET_DB_USER"),
            "password": os.getenv("TARGET_DB_PASSWORD"),
            "schema": os.getenv("TARGET_DB_SCHEMA", "staging"),
        },
    }

    # Check that all required connection settings exist
    required_fields = ["host", "database", "username", "password"]

    for database_name, settings in config.items():
        missing = [
            field for field in required_fields
            if not settings[field]
        ]

        if missing:
            raise ValueError(
                f"Missing {database_name} database setting(s): "
                + ", ".join(missing)
            )

        try:
            settings["port"] = int(settings["port"])
        except (TypeError, ValueError):
            raise ValueError(
                f"Invalid port for {database_name} database."
            )

    return config
