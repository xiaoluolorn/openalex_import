"""
OpenAlex PostgreSQL Import Configuration
"""

# =============================================================================
# Database Configuration
# =============================================================================
DB_CONFIG = {
    "host": "localhost",
    "port": 5432,
    "database": "openalex",
    "user": "postgres",
    "password": "xiaoluo0204",  # 修改为你的密码
}

# =============================================================================
# Data Path Configuration
# =============================================================================
# OpenAlex快照数据根目录（包含.gz文件的目录）
# 示例结构：
#   /path/to/openalex/
#       works/
#           updated_date=2024-01-01/
#               part_000.gz
#               part_001.gz
#               ...
#       authors/
#           ...
#       sources/
#           ...
#       institutions/
#           ...
#       concepts/
#           ...
#       publishers/
#           ...
#       funders/
#           ...
#       topics/
#           ...

OPENALEX_DATA_PATH = r"\\192.168.31.125\openalex\data"  # 修改为你的数据路径

# =============================================================================
# Import Configuration
# =============================================================================
# 并行导入的worker数量（建议设置为CPU核心数）
NUM_WORKERS = 4

# 每批处理的记录数
BATCH_SIZE = 10000

# 是否跳过已存在的记录（用于断点续传）
SKIP_EXISTING = True

# 日志级别
LOG_LEVEL = "INFO"  # DEBUG, INFO, WARNING, ERROR

# =============================================================================
# Entity Configuration
# =============================================================================
# 要导入的实体列表（可以根据需要选择性导入）
ENTITIES_TO_IMPORT = [
    "funders",
    "topics"
]
