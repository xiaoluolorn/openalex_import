# OpenAlex PostgreSQL Import Tool

将OpenAlex数据导入PostgreSQL数据库的工具。

## 目录结构

```
openalex_import/
├── config.py           # 配置文件
├── schema.sql          # 数据库表结构
├── import_openalex.py  # 主导入脚本
├── requirements.txt    # Python依赖
└── README.md          # 本文件
```

## 前置要求

1. **Python 3.8+**
2. **PostgreSQL 12+**
3. **OpenAlex数据快照**（.gz格式）

## 安装步骤

### 1. 安装PostgreSQL

**Windows:**
- 下载: https://www.postgresql.org/download/windows/
- 安装时记住设置的密码

**macOS:**
```bash
brew install postgresql
brew services start postgresql
```

**Linux (Ubuntu/Debian):**
```bash
sudo apt update
sudo apt install postgresql postgresql-contrib
sudo systemctl start postgresql
```

### 2. 创建数据库

```bash
# 登录PostgreSQL
psql -U postgres

# 创建数据库
CREATE DATABASE openalex;

# 退出
\q
```

### 3. 安装Python依赖

```bash
cd openalex_import
pip install -r requirements.txt
```

### 4. 修改配置

编辑 `config.py` 文件：

```python
# 修改数据库连接信息
DB_CONFIG = {
    "host": "localhost",
    "port": 5432,
    "database": "openalex",
    "user": "postgres",
    "password": "你的密码"  # ← 修改这里
}

# 修改OpenAlex数据路径
OPENALEX_DATA_PATH = "/path/to/openalex"  # ← 修改为你的数据路径
```

## 使用方法

### 1. 初始化数据库

```bash
python import_openalex.py --init-db
```

这将创建所有必要的表和索引。

### 2. 导入数据

**导入单个实体：**
```bash
# 导入作者
python import_openalex.py --entity authors

# 导入著作
python import_openalex.py --entity works

# 导入期刊
python import_openalex.py --entity sources
```

**导入所有实体：**
```bash
python import_openalex.py --all
```

**可用的实体类型：**
- `authors` - 作者
- `works` - 著作/论文
- `sources` - 期刊/会议
- `institutions` - 机构
- `publishers` - 出版商
- `funders` - 资助者
- `concepts` - 概念
- `topics` - 主题

### 3. 自定义数据路径

```bash
python import_openalex.py --entity authors --data-path /custom/path/to/openalex
```

## OpenAlex数据目录结构

脚本期望以下目录结构：

```
/path/to/openalex/
├── authors/
│   ├── updated_date=2024-01-01/
│   │   ├── part_000.gz
│   │   ├── part_001.gz
│   │   └── ...
│   └── updated_date=2024-01-02/
│       └── ...
├── works/
│   └── ...
├── sources/
│   └── ...
└── ...
```

每个 `.gz` 文件包含多行JSON，每行是一个独立的JSON对象。

## 性能优化

1. **调整批处理大小**（config.py）：
   ```python
   BATCH_SIZE = 10000  # 默认10000，可以根据内存调整
   ```

2. **PostgreSQL优化**：
   ```sql
   -- 增加内存
   ALTER SYSTEM SET shared_buffers = '4GB';
   ALTER SYSTEM SET work_mem = '256MB';
   ALTER SYSTEM SET maintenance_work_mem = '1GB';
   
   -- 重启PostgreSQL生效
   ```

3. **导入顺序建议**：
   - 先导入基础实体：authors, institutions, sources, publishers, funders, concepts, topics
   - 最后导入works（因为works引用其他表）

## 数据库查询示例

```sql
-- 查询作者数量
SELECT COUNT(*) FROM author;

-- 查询特定年份的论文
SELECT COUNT(*) FROM work WHERE publication_year = 2023;

-- 查询高被引论文
SELECT work_id, title, cited_by_count 
FROM work 
ORDER BY cited_by_count DESC 
LIMIT 10;

-- 查询作者及其论文数
SELECT a.display_name, a.works_count, a.cited_by_count
FROM author a
ORDER BY a.cited_by_count DESC
LIMIT 20;
```

## 故障排除

### 连接错误
```
Error: could not connect to server
```
- 检查PostgreSQL是否启动
- 检查config.py中的连接信息是否正确

### 内存不足
```
Error: out of memory
```
- 减小config.py中的BATCH_SIZE
- 增加PostgreSQL的work_mem设置

### 导入中断
- 脚本支持断点续传，重新运行即可跳过已导入的记录

## 许可证

MIT License
