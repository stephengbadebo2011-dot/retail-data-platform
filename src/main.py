
import os
import logging
from pathlib import Path
from datetime import datetime

import pandas as pd
import sqlalchemy
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL
from sqlalchemy.dialects.postgresql import insert
from dotenv import load_dotenv


# ============================================================
# 1. PROJECT CONFIGURATION
# ============================================================

project_folder = Path(__file__).resolve().parent.parent

load_dotenv(project_folder / ".env", override=True)


def get_config():
    config = {
        "source": {
            "host": os.getenv("SOURCE_DB_HOST"),
            "port": os.getenv("SOURCE_DB_PORT"),
            "database": os.getenv("SOURCE_DB_NAME"),
            "username": os.getenv("SOURCE_DB_USER"),
            "password": os.getenv("SOURCE_DB_PASSWORD"),
            "schema": os.getenv("SOURCE_DB_SCHEMA")
        },
        "target": {
            "host": os.getenv("TARGET_DB_HOST"),
            "port": os.getenv("TARGET_DB_PORT"),
            "database": os.getenv("TARGET_DB_NAME"),
            "username": os.getenv("TARGET_DB_USER"),
            "password": os.getenv("TARGET_DB_PASSWORD"),
            "schema": os.getenv("TARGET_DB_SCHEMA")
        }
    }

    for database_name, settings in config.items():
        missing = [
            key for key, value in settings.items()
            if not value
        ]

        if missing:
            raise ValueError(
                f"Missing {database_name} database settings: {missing}"
            )

    return config


db_config = get_config()


# ============================================================
# 2. DATABASE CONNECTIONS
# ============================================================

def create_db_engine(config):
    connection_url = URL.create(
        drivername="postgresql+psycopg2",
        username=config["username"],
        password=config["password"],
        host=config["host"],
        port=int(config["port"]),
        database=config["database"]
    )

    return create_engine(
        connection_url,
        pool_pre_ping=True
    )


source_engine = create_db_engine(db_config["source"])
target_engine = create_db_engine(db_config["target"])


# Actual schemas in the two Supabase databases
SOURCE_SCHEMA = db_config["source"]["schema"]
TARGET_SCHEMA = db_config["target"]["schema"]


# ============================================================
# 3. SOURCE TABLES
# ============================================================

source_tables = [
    "customers",
    "addresses",
    "categories",
    "products",
    "orders",
    "order_items",
    "payments"
]


primary_keys = {
    "customers": "customer_id",
    "addresses": "address_id",
    "categories": "category_id",
    "products": "product_id",
    "orders": "order_id",
    "order_items": "order_item_id",
    "payments": "payment_id"
}


# ============================================================
# 4. LOGGING CONFIGURATION
# ============================================================

log_folder = project_folder / "logs"
log_folder.mkdir(parents=True, exist_ok=True)

log_file = log_folder / "etl_pipeline.log"

logger = logging.getLogger("retail_etl")
logger.setLevel(logging.INFO)

if not logger.handlers:
    file_handler = logging.FileHandler(
        log_file,
        encoding="utf-8"
    )

    console_handler = logging.StreamHandler()

    formatter = logging.Formatter(
        "%(asctime)s | %(levelname)s | %(message)s"
    )

    file_handler.setFormatter(formatter)
    console_handler.setFormatter(formatter)

    logger.addHandler(file_handler)
    logger.addHandler(console_handler)

logger.info("ETL logging system initialized successfully.")


# ============================================================
# 5. DATA EXTRACTION
# ============================================================

def extract_table(table_name, chunk_size=1000):

    if table_name not in source_tables:
        raise ValueError(f"Invalid source table: {table_name}")

    query = text(
        f'SELECT * FROM "{SOURCE_SCHEMA}"."{table_name}"'
    )

    logger.info(f"Starting extraction: {table_name}")

    with source_engine.connect() as connection:

        for chunk in pd.read_sql_query(
            query,
            connection,
            chunksize=chunk_size
        ):
            logger.info(
                f"{table_name}: extracted {len(chunk)} rows"
            )

            yield chunk

    logger.info(f"Extraction completed: {table_name}")


# ============================================================
# 6. EXPECTED SOURCE COLUMNS
# ============================================================

expected_columns = {
    "customers": [
        "customer_id", "first_name", "last_name", "email",
        "phone", "signup_date", "is_active", "created_at",
        "updated_at"
    ],

    "addresses": [
        "address_id", "customer_id", "address_type",
        "address_line", "city", "state", "country",
        "postal_code", "is_default", "created_at", "updated_at"
    ],

    "categories": [
        "category_id", "category_name", "description",
        "created_at", "updated_at"
    ],

    "products": [
        "product_id", "category_id", "sku", "product_name",
        "unit_price", "cost_price", "is_active",
        "created_at", "updated_at"
    ],

    "orders": [
        "order_id", "customer_id", "shipping_address_id",
        "order_date", "status", "total_amount",
        "created_at", "updated_at"
    ],

    "order_items": [
        "order_item_id", "order_id", "product_id", "quantity",
        "unit_price", "discount_pct", "created_at", "updated_at"
    ],

    "payments": [
        "payment_id", "order_id", "payment_method",
        "payment_status", "amount", "transaction_ref",
        "paid_at", "created_at", "updated_at"
    ]
}


# ============================================================
# 7. DATA VALIDATION
# ============================================================

def validate_source_table(table_name, dataframe):

    if table_name not in expected_columns:
        raise ValueError(
            f"No column configuration found for {table_name}"
        )

    expected = set(expected_columns[table_name])
    actual = set(dataframe.columns)

    missing = expected - actual
    unexpected = actual - expected

    if missing or unexpected:
        raise ValueError(
            f"{table_name} validation failed. "
            f"Missing: {missing}. Unexpected: {unexpected}"
        )

    if dataframe.empty:
        raise ValueError(
            f"{table_name} contains no records."
        )

    logger.info(
        f"{table_name}: source validation passed "
        f"({len(dataframe)} rows)"
    )

    return True


# ============================================================
# 8. DATA PREPARATION
# ============================================================

def prepare_dataframe(table_name, dataframe):

    if table_name not in primary_keys:
        raise ValueError(f"Invalid table: {table_name}")

    dataframe = dataframe.copy()

    dataframe.columns = (
        dataframe.columns.str.strip().str.lower()
    )

    primary_key = primary_keys[table_name]

    if dataframe[primary_key].duplicated().any():
        raise ValueError(
            f"{table_name} contains duplicate {primary_key} values."
        )

    if dataframe[primary_key].isna().any():
        raise ValueError(
            f"{table_name} contains missing {primary_key} values."
        )

    logger.info(
        f"{table_name}: preparation completed "
        f"({len(dataframe)} rows)"
    )

    return dataframe


# ============================================================
# 9. DATA LOADING - UPSERT
# ============================================================

def load_table(table_name, dataframe, chunk_size=500):

    if table_name not in primary_keys:
        raise ValueError(f"Invalid table: {table_name}")

    if dataframe.empty:
        return 0

    primary_key = primary_keys[table_name]
    total_loaded = 0

    for start in range(0, len(dataframe), chunk_size):

        chunk = dataframe.iloc[
            start:start + chunk_size
        ].copy()

        # Convert missing values to None
        chunk = chunk.astype(object).where(
            pd.notna(chunk), None
        )

        records = chunk.to_dict(orient="records")

        table_insert = insert(
            sqlalchemy.Table(
                table_name,
                sqlalchemy.MetaData(),
                autoload_with=target_engine,
                schema=TARGET_SCHEMA
            )
        ).values(records)

        update_columns = {
            column.name: table_insert.excluded[column.name]
            for column in table_insert.table.columns
            if column.name != primary_key
        }

        upsert_statement = table_insert.on_conflict_do_update(
            index_elements=[primary_key],
            set_=update_columns
        )

        with target_engine.begin() as connection:
            connection.execute(upsert_statement)

        total_loaded += len(chunk)

    logger.info(
        f"{table_name}: {total_loaded} rows loaded successfully"
    )

    return total_loaded


# ============================================================
# 10. LOADING STRATEGIES
# ============================================================

incremental_tables = [
    "customers",
    "addresses",
    "orders",
    "order_items",
    "payments"
]

full_refresh_tables = [
    "categories",
    "products"
]


# ============================================================
# 11. INCREMENTAL EXTRACTION
# ============================================================

def extract_incremental(table_name):

    if table_name not in incremental_tables:
        raise ValueError(
            f"{table_name} is not configured for incremental loading."
        )

    with target_engine.connect() as connection:

        watermark = connection.execute(
            text(f"""
                SELECT last_successful_watermark
                FROM "{TARGET_SCHEMA}".etl_watermarks
                WHERE table_name = :table_name
            """),
            {"table_name": table_name}
        ).scalar()

    if watermark is None:
        raise ValueError(
            f"No watermark found for {table_name}"
        )

    with source_engine.connect() as connection:

        cutoff = connection.execute(
            text("SELECT CURRENT_TIMESTAMP")
        ).scalar()

    # One-day overlap to capture late-arriving updates
    extraction_start = watermark - pd.Timedelta(days=1)

    query = text(f"""
        SELECT *
        FROM "{SOURCE_SCHEMA}"."{table_name}"
        WHERE updated_at >= :start_time
          AND updated_at <= :cutoff
        ORDER BY updated_at
    """)

    with source_engine.connect() as connection:

        dataframe = pd.read_sql_query(
            query,
            connection,
            params={
                "start_time": extraction_start,
                "cutoff": cutoff
            }
        )

    logger.info(
        f"{table_name}: extracted "
        f"{len(dataframe)} incremental rows"
    )

    return dataframe, cutoff


# ============================================================
# 12. ETL RUN LOGGING
# ============================================================

def log_etl_run(
    table_name,
    run_started_at,
    run_completed_at,
    rows_extracted,
    rows_loaded,
    status,
    error_message=None
):

    with target_engine.begin() as connection:

        connection.execute(
            text(f"""
                INSERT INTO "{TARGET_SCHEMA}".etl_run_log (
                    table_name,
                    run_started_at,
                    run_completed_at,
                    rows_extracted,
                    rows_loaded,
                    status,
                    error_message
                )
                VALUES (
                    :table_name,
                    :run_started_at,
                    :run_completed_at,
                    :rows_extracted,
                    :rows_loaded,
                    :status,
                    :error_message
                )
            """),
            {
                "table_name": table_name,
                "run_started_at": run_started_at,
                "run_completed_at": run_completed_at,
                "rows_extracted": rows_extracted,
                "rows_loaded": rows_loaded,
                "status": status,
                "error_message": error_message
            }
        )


# ============================================================
# 13. INCREMENTAL LOAD CONTROLLER
# ============================================================

def run_incremental_load(table_name):

    run_started_at = datetime.now().astimezone()

    rows_extracted = 0
    rows_loaded = 0

    try:

        dataframe, cutoff = extract_incremental(table_name)

        rows_extracted = len(dataframe)

        if not dataframe.empty:

            validate_source_table(table_name, dataframe)

            dataframe = prepare_dataframe(
                table_name,
                dataframe
            )

            rows_loaded = load_table(
                table_name,
                dataframe
            )

        # Update watermark after successful processing
        with target_engine.begin() as connection:

            connection.execute(
                text(f"""
                    UPDATE "{TARGET_SCHEMA}".etl_watermarks
                    SET last_successful_watermark = :cutoff,
                        updated_at = CURRENT_TIMESTAMP
                    WHERE table_name = :table_name
                """),
                {
                    "cutoff": cutoff,
                    "table_name": table_name
                }
            )

        run_completed_at = datetime.now().astimezone()

        log_etl_run(
            table_name,
            run_started_at,
            run_completed_at,
            rows_extracted,
            rows_loaded,
            "SUCCESS"
        )

        logger.info(
            f"{table_name}: incremental load completed successfully"
        )

        return rows_extracted, rows_loaded

    except Exception as error:

        run_completed_at = datetime.now().astimezone()

        try:
            log_etl_run(
                table_name,
                run_started_at,
                run_completed_at,
                rows_extracted,
                rows_loaded,
                "FAILED",
                str(error)
            )
        except Exception:
            logger.exception(
                f"{table_name}: failed to record ETL failure"
            )

        logger.exception(
            f"{table_name}: incremental load failed"
        )

        raise


# ============================================================
# 14. FULL REFRESH CONTROLLER
# ============================================================

def run_full_refresh(table_name):

    if table_name not in full_refresh_tables:
        raise ValueError(
            f"{table_name} is not configured for full refresh."
        )

    run_started_at = datetime.now().astimezone()

    rows_extracted = 0
    rows_loaded = 0

    try:

        chunks = list(extract_table(table_name))

        if not chunks:
            raise ValueError(
                f"No records extracted from {table_name}"
            )

        dataframe = pd.concat(
            chunks,
            ignore_index=True
        )

        rows_extracted = len(dataframe)

        validate_source_table(table_name, dataframe)

        dataframe = prepare_dataframe(
            table_name,
            dataframe
        )

        rows_loaded = load_table(
            table_name,
            dataframe
        )

        run_completed_at = datetime.now().astimezone()

        log_etl_run(
            table_name,
            run_started_at,
            run_completed_at,
            rows_extracted,
            rows_loaded,
            "SUCCESS"
        )

        logger.info(
            f"{table_name}: full refresh completed successfully"
        )

        return rows_extracted, rows_loaded

    except Exception as error:

        run_completed_at = datetime.now().astimezone()

        try:
            log_etl_run(
                table_name,
                run_started_at,
                run_completed_at,
                rows_extracted,
                rows_loaded,
                "FAILED",
                str(error)
            )
        except Exception:
            logger.exception(
                f"{table_name}: failed to record ETL failure"
            )

        logger.exception(
            f"{table_name}: full refresh failed"
        )

        raise


# ============================================================
# 15. RETRY HANDLING
# ============================================================

def run_with_retries(
    operation,
    table_name,
    max_attempts=3
):

    for attempt in range(1, max_attempts + 1):

        try:

            logger.info(
                f"{table_name}: attempt "
                f"{attempt} of {max_attempts}"
            )

            return operation(table_name)

        except Exception:

            logger.exception(
                f"{table_name}: attempt {attempt} failed"
            )

            if attempt == max_attempts:

                logger.error(
                    f"{table_name}: all retry attempts failed"
                )

                raise


# ============================================================
# 16. MAIN ETL PIPELINE
# ============================================================

def run_pipeline():

    logger.info("=" * 60)
    logger.info("RETAIL ETL PIPELINE STARTED")
    logger.info("=" * 60)

    # Process incremental tables
    for table_name in incremental_tables:

        run_with_retries(
            run_incremental_load,
            table_name
        )

    # Process full refresh tables
    for table_name in full_refresh_tables:

        run_with_retries(
            run_full_refresh,
            table_name
        )

    logger.info("=" * 60)
    logger.info("RETAIL ETL PIPELINE COMPLETED")
    logger.info("=" * 60)


# ============================================================
# 17. EXECUTION ENTRY POINT
# ============================================================

if __name__ == "__main__":

    try:
        run_pipeline()

    except Exception:

        logger.exception(
            "ETL pipeline terminated due to an error."
        )

        raise



def test_connections():
    with source_engine.connect() as connection:
        print("Source database:", connection.execute(
            text("SELECT current_database()")
        ).scalar())

    with target_engine.connect() as connection:
        print("Warehouse database:", connection.execute(
            text("SELECT current_database()")
        ).scalar())


if __name__ == "__main__":
    test_connections()