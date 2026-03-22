# OpenAlex PostgreSQL Import Tool

将OpenAlex数据导入PostgreSQL数据库的工具。

## 目录结构

```
openalex_import/
├── config.py           # 配置文件
<<<<<<< HEAD
├── schema.sql          # 数据库表结构（完整版）
=======
├── schema.sql          # 数据库表结构
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
<<<<<<< HEAD
    "password": "xiaoluo0204"  # ← 修改这里
}

# 修改OpenAlex数据路径
OPENALEX_DATA_PATH = "\\192.168.31.125\openalex\data"  # ← 修改为你的数据路径
=======
    "password": "你的密码"  # ← 修改这里
}

# 修改OpenAlex数据路径
OPENALEX_DATA_PATH = "/path/to/openalex"  # ← 修改为你的数据路径
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
```

## 使用方法

### 1. 初始化数据库

```bash
python import_openalex.py --init-db
```

<<<<<<< HEAD
这将创建所有必要的表和索引，包括：
- 基础实体表（author, institution, source, publisher, funder, concept, topic）
- 关系表（work_author, work_concept, work_topic, work_location, work_reference, work_grant等）
- 文本内容表（work_title, work_abstract）
- 聚合视图（work_detail, citation）
- 层次分类表（domain, field, subfield及其关系）
- 规范化查找表（country, work_type, oa_status等）
=======
这将创建所有必要的表和索引。
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8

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

<<<<<<< HEAD
## 数据库结构

本工具创建的数据库结构基于CWTS OpenAlex数据库设计，包含以下主要组件：

### 查找表（规范化参考数据）
- `country` - 国家代码和名称
- `work_type` - 著作类型
- `oa_status` - 开放获取状态
- `doi_registration_agency` - DOI注册机构
- `apc_provenance` - APC来源
- `fulltext_origin` - 全文来源
- `license` - 许可证类型
- `version` - 版本
- `author_position` - 作者位置
- `raw_author_name` - 原始作者名称
- `raw_affiliation_string` - 原始机构字符串
- `keyword` - 关键词
- `mesh_descriptor` - MeSH描述符
- `mesh_qualifier` - MeSH限定词
- `sustainable_development_goal` - 可持续发展目标
- `data_source` - 数据源

### 层次分类表
- `domain` - 领域（顶级分类）
- `field` - 字段（二级分类）
- `subfield` - 子字段（三级分类）
- `topic` - 主题（四级分类）
- 各种关系表（domain_field, field_subfield, subfield_topic等）

### 基础实体表
- `author` - 作者
- `institution` - 机构
- `source` - 期刊/会议
- `publisher` - 出版商
- `funder` - 资助者
- `concept` - 概念
- `topic` - 主题
- `work` - 著作（核心表）

### 关系表
- `work_author` - 著作-作者关系
- `work_concept` - 著作-概念关系
- `work_topic` - 著作-主题关系
- `work_location` - 著作-来源位置
- `work_reference` - 引用关系
- `work_grant` - 资助关系
- `work_keyword` - 著作-关键词关系
- `work_mesh` - 著作-MeSH关系
- `work_sustainable_development_goal` - 著作-SDG关系
- `work_data_source` - 著作-数据源关系
- `work_affiliation` - 著作-机构关系
- `work_author_affiliation` - 著作-作者-机构关系
- `work_affiliation_institution` - 著作-机构-具体机构关系

### 文本内容表
- `work_title` - 著作标题
- `work_abstract` - 著作摘要

### 聚合视图
- `work_detail` - 著作详细信息（聚合视图）
- `citation` - 引用关系（含自引标记）

### 导入日志
- `import_log` - 导入日志

=======
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
<<<<<<< HEAD

-- 查询引用关系
SELECT 
    w1.title AS citing_work,
    w2.title AS cited_work,
    c.pub_year,
    c.is_self_cit
FROM citation c
JOIN work w1 ON c.citing_work_id = w1.work_id
JOIN work w2 ON c.cited_work_id = w2.work_id
WHERE w1.work_id = 123456789;

-- 查询著作详细信息
SELECT 
    author_first,
    author_et_al,
    title,
    source,
    pub_year,
    doi,
    n_cits,
    n_self_cits
FROM work_detail
WHERE pub_year = 2023
ORDER BY n_cits DESC
LIMIT 20;

-- 查询开放获取状态分布
SELECT 
    oa_status,
    COUNT(*) AS work_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage
FROM work
GROUP BY oa_status
ORDER BY work_count DESC;

-- 查询机构合作关系
SELECT 
    i1.display_name AS institution1,
    i2.display_name AS institution2,
    COUNT(DISTINCT w.work_id) AS collaboration_count
FROM work_affiliation_institution wai1
JOIN work_affiliation_institution wai2 ON wai1.work_id = wai2.work_id 
    AND wai1.institution_id < wai2.institution_id
JOIN institution i1 ON wai1.institution_id = i1.institution_id
JOIN institution i2 ON wai2.institution_id = i2.institution_id
JOIN work w ON wai1.work_id = w.work_id
WHERE w.publication_year = 2023
GROUP BY i1.display_name, i2.display_name
ORDER BY collaboration_count DESC
LIMIT 20;
=======
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
