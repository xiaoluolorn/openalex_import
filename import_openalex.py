"""
OpenAlex Data Import Tool for PostgreSQL
=========================================
This script imports OpenAlex data from gzipped JSON snapshots into PostgreSQL.

Usage:
    python import_openalex.py [--entity ENTITY] [--all] [--init-db]

Examples:
    # Initialize database (create tables)
    python import_openalex.py --init-db

    # Import specific entity
    python import_openalex.py --entity authors

    # Import all entities
    python import_openalex.py --all
"""

import gzip
import json
import logging
import os
import sys
import argparse
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Optional, Any, Generator
from concurrent.futures import ProcessPoolExecutor, as_completed
import multiprocessing

try:
    import psycopg2
    from psycopg2.extras import execute_values, Json
except ImportError:
    print("Error: psycopg2 not installed. Run: pip install psycopg2-binary")
    sys.exit(1)

from config import DB_CONFIG, OPENALEX_DATA_PATH, NUM_WORKERS, BATCH_SIZE, LOG_LEVEL

# =============================================================================
# Logging Configuration
# =============================================================================
logging.basicConfig(
    level=getattr(logging, LOG_LEVEL),
    format="%(asctime)s - %(levelname)s - %(message)s",
    handlers=[logging.StreamHandler(), logging.FileHandler("import_openalex.log")],
)
logger = logging.getLogger(__name__)


# =============================================================================
# Database Connection
# =============================================================================
def get_db_connection(auto_create_db=False):
    """Create a new database connection."""
    if auto_create_db:
        # First connect to postgres database to create target database
        temp_config = DB_CONFIG.copy()
        target_db = temp_config.pop("database")
        temp_config["database"] = "postgres"
        
        try:
            conn = psycopg2.connect(**temp_config)
            conn.autocommit = True
            with conn.cursor() as cur:
                # Check if database exists
                cur.execute("SELECT 1 FROM pg_database WHERE datname = %s", (target_db,))
                if not cur.fetchone():
                    cur.execute(f"CREATE DATABASE {target_db}")
                    logger.info(f"Database '{target_db}' created successfully")
                else:
                    logger.info(f"Database '{target_db}' already exists")
            conn.close()
        except Exception as e:
            logger.error(f"Failed to create database: {e}")
            raise
    
    return psycopg2.connect(**DB_CONFIG)
    """Create a new database connection."""
    return psycopg2.connect(**DB_CONFIG)


def execute_sql_file(conn, filepath: str):
    """Execute a SQL file."""
    with open(filepath, "r", encoding="utf-8") as f:
        sql = f.read()
    with conn.cursor() as cur:
        cur.execute(sql)
    conn.commit()
    logger.info(f"Executed SQL file: {filepath}")


# =============================================================================
# Data Parsing Functions
# =============================================================================
def extract_id_from_openalex(openalex_id) -> Optional[int]:
    """Extract numeric ID from OpenAlex ID (e.g., 'W1234567' -> 1234567)."""
    if openalex_id is None:
        return None
    # If already an integer, return it directly
    if isinstance(openalex_id, int):
        return openalex_id
    # Convert to string if needed
    openalex_id = str(openalex_id)
    if not openalex_id:
        return None
    # Remove URL prefix first
    if openalex_id.startswith("https://openalex.org/"):
        openalex_id = openalex_id[len("https://openalex.org/"):]
    # Remove single letter prefix (W, A, S, I, C, P, F, T)
    if openalex_id and openalex_id[0] in "WASICPFT":
        openalex_id = openalex_id[1:]
    try:
        return int(openalex_id)
    except ValueError:
        return None
    """Extract numeric ID from OpenAlex ID (e.g., 'W1234567' -> 1234567)."""
    if not openalex_id:
        return None
    # Remove URL prefix first
    if openalex_id.startswith("https://openalex.org/"):
        openalex_id = openalex_id[len("https://openalex.org/"):]
    # Remove single letter prefix (W, A, S, I, C, P, F, T)
    if openalex_id and openalex_id[0] in "WASICPFT":
        openalex_id = openalex_id[1:]
    try:
        return int(openalex_id)
    except ValueError:
        return None
    """Extract numeric ID from OpenAlex ID (e.g., 'W1234567' -> 1234567)."""
    if not openalex_id:
        return None
    # Remove prefix (W, A, S, I, etc.) and extract number
    for prefix in ["https://openalex.org/", "W", "A", "S", "I", "C", "P", "F", "T"]:
        if openalex_id.startswith(prefix):
            openalex_id = openalex_id[len(prefix) :]
            break
    try:
        return int(openalex_id)
    except ValueError:
        return None


def safe_get(obj: dict, *keys, default=None):
    """Safely get nested dictionary value."""
    result = obj
    for key in keys:
        if isinstance(result, dict):
            result = result.get(key)
        else:
            return default
    return result if result is not None else default


def parse_author(data: dict) -> dict:
    """Parse author JSON data."""
    return {
        "author_id": extract_id_from_openalex(data.get("id")),
        "display_name": data.get("display_name"),
        "orcid": data.get("orcid", "").replace("https://orcid.org/", "")
        if data.get("orcid")
        else None,
        "openalex_id": data.get("id", "").replace("https://openalex.org/", ""),
        "scopus_id": extract_id_from_openalex(data.get("ids", {}).get("scopus")),
        "wikipedia_url": data.get("ids", {}).get("wikipedia"),
        "works_count": data.get("works_count", 0),
        "cited_by_count": data.get("cited_by_count", 0),
        "summary_stats": Json(data.get("summary_stats"))
        if data.get("summary_stats")
        else None,
        "ids": Json(data.get("ids")) if data.get("ids") else None,
        "affiliations": Json(data.get("affiliations"))
        if data.get("affiliations")
        else None,
        "topics": Json(data.get("topics")) if data.get("topics") else None,
        "updated_date": data.get("updated_date"),
        "created_date": data.get("created_date"),
    }


def parse_institution(data: dict) -> dict:
    """Parse institution JSON data."""
    return {
        "institution_id": extract_id_from_openalex(data.get("id")),
        "display_name": data.get("display_name"),
        "ror_id": data.get("ror", "").replace("https://ror.org/", "")
        if data.get("ror")
        else None,
        "country_code": safe_get(data, "country_code"),
        "type": data.get("type"),
        "homepage_url": data.get("homepage_url"),
        "wikipedia_url": safe_get(data, "ids", "wikipedia"),
        "openalex_id": data.get("id", "").replace("https://openalex.org/", ""),
        "mag_id": extract_id_from_openalex(safe_get(data, "ids", "mag")),
        "grid_id": safe_get(data, "ids", "grid"),
        "wikidata_id": safe_get(data, "ids", "wikidata"),
        "works_count": data.get("works_count", 0),
        "cited_by_count": data.get("cited_by_count", 0),
        "summary_stats": Json(data.get("summary_stats"))
        if data.get("summary_stats")
        else None,
        "geo": Json(data.get("geo")) if data.get("geo") else None,
        "associated_institutions": Json(data.get("associated_institutions"))
        if data.get("associated_institutions")
        else None,
        "updated_date": data.get("updated_date"),
        "created_date": data.get("created_date"),
    }


def parse_source(data: dict) -> dict:
    """Parse source (journal) JSON data."""
    return {
        "source_id": extract_id_from_openalex(data.get("id")),
        "display_name": data.get("display_name"),
        "issn_l": data.get("issn_l"),
        "issn": Json(data.get("issn")) if data.get("issn") else None,
        "is_oa": data.get("is_oa", False),
        "is_in_doaj": data.get("is_in_doaj", False),
        "homepage_url": data.get("homepage_url"),
        "works_count": data.get("works_count", 0),
        "cited_by_count": data.get("cited_by_count", 0),
        "summary_stats": Json(data.get("summary_stats"))
        if data.get("summary_stats")
        else None,
        "ids": Json(data.get("ids")) if data.get("ids") else None,
        "publisher": extract_id_from_openalex(data.get("host_organization")),
        "abbreviated_title": data.get("abbreviated_title"),
        "type": data.get("type"),
        "openalex_id": str(data.get("id", "")).replace("https://openalex.org/", "") if data.get("id") else None,
        "mag_id": extract_id_from_openalex(safe_get(data, "ids", "mag")),
        "wikidata_id": safe_get(data, "ids", "wikidata"),
        "fatcat_id": safe_get(data, "ids", "fatcat"),
        "updated_date": data.get("updated_date"),
        "created_date": data.get("created_date"),
    }


def parse_publisher(data: dict) -> dict:
    """Parse publisher JSON data."""
    return {
        "publisher_id": extract_id_from_openalex(data.get("id")),
        "display_name": data.get("display_name"),
        "alternate_titles": Json(data.get("alternate_titles"))
        if data.get("alternate_titles")
        else None,
        "country_codes": Json(data.get("country_codes"))
        if data.get("country_codes")
        else None,
        "hierarchy_level": data.get("hierarchy_level", 0),
        "parent_publisher": extract_id_from_openalex(data.get("parent_publisher")),
        "works_count": data.get("works_count", 0),
        "cited_by_count": data.get("cited_by_count", 0),
        "sources_count": data.get("sources_count", 0),
        "ids": Json(data.get("ids")) if data.get("ids") else None,
        "updated_date": data.get("updated_date"),
        "created_date": data.get("created_date"),
    }


def parse_funder(data: dict) -> dict:
    """Parse funder JSON data."""
    return {
        "funder_id": extract_id_from_openalex(data.get("id")),
        "display_name": data.get("display_name"),
        "alternate_names": Json(data.get("alternate_names"))
        if data.get("alternate_names")
        else None,
        "country_code": data.get("country_code"),
        "description": data.get("description"),
        "homepage_url": data.get("homepage_url"),
        "ror_id": data.get("ror", "").replace("https://ror.org/", "")
        if data.get("ror")
        else None,
        "openalex_id": data.get("id", "").replace("https://openalex.org/", ""),
        "wikidata_id": safe_get(data, "ids", "wikidata"),
        "doi": safe_get(data, "ids", "doi"),
        "image_url": data.get("image_url"),
        "image_thumbnail_url": data.get("image_thumbnail_url"),
        "grants_count": data.get("grants_count", 0),
        "works_count": data.get("works_count", 0),
        "cited_by_count": data.get("cited_by_count", 0),
        "summary_stats": Json(data.get("summary_stats"))
        if data.get("summary_stats")
        else None,
        "updated_date": data.get("updated_date"),
        "created_date": data.get("created_date"),
    }


def parse_concept(data: dict) -> dict:
    """Parse concept JSON data."""
    return {
        "concept_id": extract_id_from_openalex(data.get("id")),
        "display_name": data.get("display_name"),
        "description": data.get("description"),
        "level": data.get("level"),
        "wikidata_id": safe_get(data, "ids", "wikidata"),
        "openalex_id": data.get("id", "").replace("https://openalex.org/", ""),
        "mag_id": extract_id_from_openalex(safe_get(data, "ids", "mag")),
        "wikipedia_url": safe_get(data, "ids", "wikipedia"),
        "umls": Json(data.get("umls")) if data.get("umls") else None,
        "ancestors": Json(data.get("ancestors")) if data.get("ancestors") else None,
        "related_concepts": Json(data.get("related_concepts"))
        if data.get("related_concepts")
        else None,
        "works_count": data.get("works_count", 0),
        "cited_by_count": data.get("cited_by_count", 0),
        "summary_stats": Json(data.get("summary_stats"))
        if data.get("summary_stats")
        else None,
        "image_url": data.get("image_url"),
        "image_thumbnail_url": data.get("image_thumbnail_url"),
        "international": Json(data.get("international"))
        if data.get("international")
        else None,
        "updated_date": data.get("updated_date"),
        "created_date": data.get("created_date"),
    }


def parse_topic(data: dict) -> dict:
    """Parse topic JSON data."""
    # Helper function to extract ID from URL
    def extract_id(url):
        if not url:
            return None
        parts = str(url).split("/")
        return parts[-1] if parts else None
    
    return {
        "topic_id": extract_id(data.get("id")),
        "display_name": data.get("display_name"),
        "description": data.get("description"),
        "keywords": Json(data.get("keywords")) if data.get("keywords") else None,
        "wikidata_id": safe_get(data, "ids", "wikidata"),
        "openalex_id": data.get("id", "").replace("https://openalex.org/", "") if data.get("id") else None,
        "domain_id": extract_id(safe_get(data, "domain", "id")),
        "domain_display_name": safe_get(data, "domain", "display_name"),
        "field_id": extract_id(safe_get(data, "field", "id")),
        "field_display_name": safe_get(data, "field", "display_name"),
        "subfield_id": extract_id(safe_get(data, "subfield", "id")),
        "subfield_display_name": safe_get(data, "subfield", "display_name"),
        "siblings": Json(data.get("siblings")) if data.get("siblings") else None,
        "works_count": data.get("works_count", 0),
        "cited_by_count": data.get("cited_by_count", 0),
        "updated_date": data.get("updated_date"),
        "created_date": data.get("created_date"),
    }
    """Parse topic JSON data."""
    return {
        "topic_id": data.get("id", "").split("/")[-1] if data.get("id") else None,
        "display_name": data.get("display_name"),
        "description": data.get("description"),
        "keywords": Json(data.get("keywords")) if data.get("keywords") else None,
        "wikidata_id": safe_get(data, "ids", "wikidata"),
        "openalex_id": data.get("id", "").replace("https://openalex.org/", ""),
        "domain_id": safe_get(data, "domain", "id", "").split("/")[-1]
        if safe_get(data, "domain", "id")
        else None,
        "domain_display_name": safe_get(data, "domain", "display_name"),
        "field_id": safe_get(data, "field", "id", "").split("/")[-1]
        if safe_get(data, "field", "id")
        else None,
        "field_display_name": safe_get(data, "field", "display_name"),
        "subfield_id": safe_get(data, "subfield", "id", "").split("/")[-1]
        if safe_get(data, "subfield", "id")
        else None,
        "subfield_display_name": safe_get(data, "subfield", "display_name"),
        "siblings": Json(data.get("siblings")) if data.get("siblings") else None,
        "works_count": data.get("works_count", 0),
        "cited_by_count": data.get("cited_by_count", 0),
        "updated_date": data.get("updated_date"),
        "created_date": data.get("created_date"),
    }


def parse_work(data: dict) -> dict:
    """Parse work (publication) JSON data."""
    # Extract primary location
    primary_location = data.get("primary_location", {}) or {}
    source_id = (
        extract_id_from_openalex(primary_location.get("source", {}).get("id"))
        if primary_location.get("source")
        else None
    )

    return {
        "work_id": extract_id_from_openalex(data.get("id")),
        "doi": data.get("doi", "").replace("https://doi.org/", "")
        if data.get("doi")
        else None,
        "title": data.get("title"),
        "display_name": data.get("display_name"),
        "publication_year": data.get("publication_year"),
        "publication_date": data.get("publication_date"),
        "type": data.get("type"),
        "type_crossref": data.get("type_crossref"),
        "language": data.get("language", "")[:2] if data.get("language") else None,
        "is_paratext": data.get("is_paratext", False),
        "is_retracted": data.get("is_retracted", False),
        "is_oa": data.get("open_access", {}).get("is_oa", False)
        if data.get("open_access")
        else False,
        "oa_status": safe_get(data, "open_access", "oa_status"),
        "oa_url": safe_get(data, "open_access", "oa_url"),
        "open_access": Json(data.get("open_access"))
        if data.get("open_access")
        else None,
        "authorships": Json(data.get("authorships"))
        if data.get("authorships")
        else None,
        "countries_distinct_count": data.get("countries_distinct_count", 0),
        "institutions_distinct_count": data.get("institutions_distinct_count", 0),
        "corresponding_author_ids": Json(data.get("corresponding_author_ids"))
        if data.get("corresponding_author_ids")
        else None,
        "corresponding_institution_ids": Json(data.get("corresponding_institution_ids"))
        if data.get("corresponding_institution_ids")
        else None,
        "apc_list": Json(data.get("apc_list")) if data.get("apc_list") else None,
        "apc_paid": Json(data.get("apc_paid")) if data.get("apc_paid") else None,
        "fwci": data.get("fwci"),
        "has_fulltext": data.get("has_fulltext", False),
        "fulltext_origin": data.get("fulltext_origin"),
        "cited_by_count": data.get("cited_by_count", 0),
        "cited_by_percentile_year": Json(data.get("cited_by_percentile_year"))
        if data.get("cited_by_percentile_year")
        else None,
        "biblio": Json(data.get("biblio")) if data.get("biblio") else None,
        "is_authors_truncated": data.get("is_authors_truncated", False),
        "sustainable_development_goals": Json(data.get("sustainable_development_goals"))
        if data.get("sustainable_development_goals")
        else None,
        "keywords": Json(data.get("keywords")) if data.get("keywords") else None,
        "topics": Json(data.get("topics")) if data.get("topics") else None,
        "concepts": Json(data.get("concepts")) if data.get("concepts") else None,
        "mesh": Json(data.get("mesh")) if data.get("mesh") else None,
        "locations": Json(data.get("locations")) if data.get("locations") else None,
        "best_oa_location": Json(data.get("best_oa_location"))
        if data.get("best_oa_location")
        else None,
        "primary_location": Json(primary_location) if primary_location else None,
        "referenced_works_count": data.get("referenced_works_count", 0),
        "referenced_works": Json(data.get("referenced_works"))
        if data.get("referenced_works")
        else None,
        "related_works": Json(data.get("related_works"))
        if data.get("related_works")
        else None,
        "counts_by_year": Json(data.get("counts_by_year"))
        if data.get("counts_by_year")
        else None,
        "updated_date": data.get("updated_date"),
        "created_date": data.get("created_date"),
        "openalex_id": data.get("id", "").replace("https://openalex.org/", ""),
        "mag_id": extract_id_from_openalex(safe_get(data, "ids", "mag")),
        "pmid": safe_get(data, "ids", "pmid"),
        "pmcid": safe_get(data, "ids", "pmcid"),
        "arxiv_id": safe_get(data, "ids", "arxiv"),
    }


# =============================================================================
# File Processing
# =============================================================================
def find_gz_files(data_path: str, entity: str) -> List[str]:
    """Find all .gz files for a given entity."""
    entity_path = Path(data_path) / entity
    if not entity_path.exists():
        logger.warning(f"Entity path not found: {entity_path}")
        return []

    gz_files = []
    for root, dirs, files in os.walk(entity_path):
        for file in files:
            if file.endswith(".gz"):
                gz_files.append(os.path.join(root, file))

    logger.info(f"Found {len(gz_files)} .gz files for {entity}")
    return sorted(gz_files)


def read_gz_file(filepath: str) -> Generator[dict, None, None]:
    """Read gzipped JSON file (line-delimited JSON)."""
    try:
        with gzip.open(filepath, "rt", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if line:
                    try:
                        yield json.loads(line)
                    except json.JSONDecodeError as e:
                        logger.warning(f"JSON decode error in {filepath}: {e}")
    except Exception as e:
        logger.error(f"Error reading {filepath}: {e}")


# =============================================================================
# Import Functions
# =============================================================================
ENTITY_CONFIG = {
    "authors": {
        "table": "author",
        "parse_func": parse_author,
        "conflict_key": "author_id",
        "alternative_name_table": "author_alternative_name",
    },
    "institutions": {
        "table": "institution",
        "parse_func": parse_institution,
        "conflict_key": "institution_id",
        "alternative_name_table": "institution_alternative_name",
    },
    "sources": {
        "table": "source",
        "parse_func": parse_source,
        "conflict_key": "source_id",
    },
    "publishers": {
        "table": "publisher",
        "parse_func": parse_publisher,
        "conflict_key": "publisher_id",
    },
    "funders": {
        "table": "funder",
        "parse_func": parse_funder,
        "conflict_key": "funder_id",
    },
    "concepts": {
        "table": "concept",
        "parse_func": parse_concept,
        "conflict_key": "concept_id",
    },
    "topics": {"table": "topic", "parse_func": parse_topic, "conflict_key": "topic_id"},
    "works": {"table": "work", "parse_func": parse_work, "conflict_key": "work_id"},
}


def get_column_names(table: str) -> List[str]:
    """Get column names for a table."""
    conn = get_db_connection()
    try:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT column_name 
                FROM information_schema.columns 
                WHERE table_name = %s 
                ORDER BY ordinal_position
            """,
                (table,),
            )
            return [row[0] for row in cur.fetchall()]
    finally:
        conn.close()


def import_entity(entity: str, data_path: str) -> dict:
    """Import all files for an entity."""
    if entity not in ENTITY_CONFIG:
        logger.error(f"Unknown entity: {entity}")
        return {
            "entity": entity,
            "status": "error",
            "message": f"Unknown entity: {entity}",
        }

    config = ENTITY_CONFIG[entity]
    table = config["table"]
    parse_func = config["parse_func"]
    conflict_key = config["conflict_key"]

    # Get column names
    columns = get_column_names(table)
    if not columns:
        logger.error(f"Table {table} not found or has no columns")
        return {
            "entity": entity,
            "status": "error",
            "message": f"Table {table} not found",
        }

    # Find all .gz files
    gz_files = find_gz_files(data_path, entity)
    if not gz_files:
        logger.warning(f"No .gz files found for {entity}")
        return {"entity": entity, "status": "skipped", "message": "No files found"}

    # Import statistics
    stats = {
        "entity": entity,
        "files_processed": 0,
        "records_processed": 0,
        "records_inserted": 0,
        "records_skipped": 0,
        "records_failed": 0,
        "start_time": datetime.now(),
        "status": "running",
    }

    conn = get_db_connection()
    try:
        for gz_file in gz_files:
            logger.info(f"Processing {gz_file}")
            batch = []

            for record_data in read_gz_file(gz_file):
                stats["records_processed"] += 1

                try:
                    parsed = parse_func(record_data)
                    if parsed.get(conflict_key) is None:
                        stats["records_skipped"] += 1
                        continue

                    # Build values tuple
                    values = tuple(parsed.get(col) for col in columns)
                    batch.append(values)

                    # Insert batch when full
                    if len(batch) >= BATCH_SIZE:
                        inserted = insert_batch(
                            conn, table, columns, batch, conflict_key
                        )
                        stats["records_inserted"] += inserted
                        stats["records_skipped"] += len(batch) - inserted
                        batch = []

                        if stats["records_processed"] % 100000 == 0:
                            logger.info(
                                f"{entity}: Processed {stats['records_processed']}, Inserted {stats['records_inserted']}"
                            )

                except Exception as e:
                    stats["records_failed"] += 1
                    logger.warning(f"Failed to parse record: {e}")

            # Insert remaining batch
            if batch:
                inserted = insert_batch(conn, table, columns, batch, conflict_key)
                stats["records_inserted"] += inserted
                stats["records_skipped"] += len(batch) - inserted

            stats["files_processed"] += 1
            conn.commit()

        stats["status"] = "completed"
        stats["end_time"] = datetime.now()
        duration = (stats["end_time"] - stats["start_time"]).total_seconds()
        logger.info(
            f"{entity}: Completed in {duration:.1f}s. Processed: {stats['records_processed']}, Inserted: {stats['records_inserted']}, Skipped: {stats['records_skipped']}, Failed: {stats['records_failed']}"
        )

    except Exception as e:
        stats["status"] = "error"
        stats["message"] = str(e)
        logger.error(f"Error importing {entity}: {e}")
        conn.rollback()
    finally:
        conn.close()

    return stats


def insert_batch(
    conn, table: str, columns: List[str], batch: List[tuple], conflict_key: str
) -> int:
    """Insert a batch of records with conflict handling."""
    if not batch:
        return 0

    columns_str = ", ".join(columns)

    # Build ON CONFLICT clause for upsert
    update_cols = [col for col in columns if col != conflict_key]
    update_set = ", ".join(f"{col} = EXCLUDED.{col}" for col in update_cols)

    query = f"""
        INSERT INTO {table} ({columns_str})
        VALUES %s
        ON CONFLICT ({conflict_key}) DO UPDATE SET {update_set}
    """

    try:
        with conn.cursor() as cur:
            execute_values(cur, query, batch, page_size=BATCH_SIZE)
        return len(batch)
    except Exception as e:
        logger.error(f"Batch insert error: {e}")
        conn.rollback()  # Rollback the failed batch transaction
        
        # Try individual inserts with proper transaction handling
        inserted = 0
        for record in batch:
            try:
                with conn.cursor() as cur:
                    placeholders = ", ".join(["%s"] * len(columns))
                    query = f"""
                        INSERT INTO {table} ({columns_str})
                        VALUES ({placeholders})
                        ON CONFLICT ({conflict_key}) DO UPDATE SET {update_set}
                    """
                    cur.execute(query, record)
                conn.commit()  # Commit each successful individual insert
                inserted += 1
            except Exception as e2:
                logger.warning(f"Individual insert failed: {e2}")
                conn.rollback()  # CRITICAL: Rollback failed transaction before continuing
        return inserted


def import_all_entities(data_path: str, entities: List[str]):
    """Import multiple entities sequentially."""
    results = []

    for entity in entities:
        logger.info(f"\n{'=' * 60}")
        logger.info(f"Starting import: {entity}")
        logger.info(f"{'=' * 60}")

        result = import_entity(entity, data_path)
        results.append(result)

        if result["status"] == "error":
            logger.error(f"Failed to import {entity}: {result.get('message')}")

    # Print summary
    print("\n" + "=" * 60)
    print("IMPORT SUMMARY")
    print("=" * 60)
    for result in results:
        status = result["status"].upper()
        entity = result["entity"]
        if status == "COMPLETED":
            processed = result["records_processed"]
            inserted = result["records_inserted"]
            print(
                f"{entity:20} {status:10} Processed: {processed:>10,}  Inserted: {inserted:>10,}"
            )
        else:
            print(f"{entity:20} {status:10} {result.get('message', '')}")


# =============================================================================
# CLI Interface
# =============================================================================
def main():
    parser = argparse.ArgumentParser(description="Import OpenAlex data into PostgreSQL")
    parser.add_argument(
        "--init-db", action="store_true", help="Initialize database (create tables)"
    )
    parser.add_argument(
        "--entity",
        type=str,
        help="Import specific entity (authors, works, sources, etc.)",
    )
    parser.add_argument("--all", action="store_true", help="Import all entities")
    parser.add_argument("--data-path", type=str, help="Override data path from config")

    args = parser.parse_args()

    data_path = args.data_path or OPENALEX_DATA_PATH

    if args.init_db:
        print("Initializing database...")
        schema_path = os.path.join(os.path.dirname(__file__), "schema.sql")
        if not os.path.exists(schema_path):
            print(f"Error: schema.sql not found at {schema_path}")
            sys.exit(1)

        # Auto create database if not exists
        conn = get_db_connection(auto_create_db=True)
        try:
            execute_sql_file(conn, schema_path)
            print("Database initialized successfully!")
        except Exception as e:
            print(f"Error initializing database: {e}")
            sys.exit(1)
        finally:
            conn.close()

    elif args.entity:
        if args.entity not in ENTITY_CONFIG:
            print(f"Error: Unknown entity '{args.entity}'")
            print(f"Available entities: {', '.join(ENTITY_CONFIG.keys())}")
            sys.exit(1)

        print(f"Importing {args.entity} from {data_path}...")
        result = import_entity(args.entity, data_path)
        print(f"\nStatus: {result['status']}")
        if result["status"] == "completed":
            print(f"Records processed: {result['records_processed']:,}")
            print(f"Records inserted: {result['records_inserted']:,}")

    elif args.all:
        from config import ENTITIES_TO_IMPORT

        print(f"Importing all entities from {data_path}...")
        import_all_entities(data_path, ENTITIES_TO_IMPORT)

    else:
        parser.print_help()


if __name__ == "__main__":
    main()
