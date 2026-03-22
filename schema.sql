-- =============================================================================
-- OpenAlex PostgreSQL Database Schema
-- Based on CWTS OpenAlex Database Structure
-- Adapted for PostgreSQL
-- =============================================================================

-- 创建数据库（如果不存在）
-- CREATE DATABASE openalex;

-- 使用数据库
-- \c openalex;

-- =============================================================================
-- 基础实体表
-- =============================================================================

-- 作者表
CREATE TABLE IF NOT EXISTS author (
    author_id BIGINT PRIMARY KEY,
    display_name TEXT,
    orcid VARCHAR(19),
    openalex_id VARCHAR(12) NOT NULL,
    scopus_id BIGINT,
    wikipedia_url TEXT,
    works_count INTEGER DEFAULT 0,
    cited_by_count INTEGER DEFAULT 0,
    summary_stats JSONB,
    ids JSONB,
    affiliations JSONB,
    topics JSONB,
    updated_date TIMESTAMP WITH TIME ZONE,
    created_date TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_author_orcid ON author(orcid);
CREATE INDEX idx_author_openalex_id ON author(openalex_id);
CREATE INDEX idx_author_scopus_id ON author(scopus_id);

-- 作者替代名称
CREATE TABLE IF NOT EXISTS author_alternative_name (
    author_id BIGINT NOT NULL,
    alternative_name_seq SMALLINT NOT NULL,
    alternative_name TEXT NOT NULL,
    PRIMARY KEY (author_id, alternative_name_seq),
    FOREIGN KEY (author_id) REFERENCES author(author_id)
);

-- 机构表
CREATE TABLE IF NOT EXISTS institution (
    institution_id BIGINT PRIMARY KEY,
    display_name TEXT,
    ror_id VARCHAR(100),
    country_code VARCHAR(2),
    type TEXT,
    homepage_url TEXT,
    wikipedia_url TEXT,
    openalex_id VARCHAR(12) NOT NULL,
    mag_id BIGINT,
    grid_id VARCHAR(50),
    wikidata_id VARCHAR(50),
    works_count INTEGER DEFAULT 0,
    cited_by_count INTEGER DEFAULT 0,
    summary_stats JSONB,
    geo JSONB,
    associated_institutions JSONB,
    updated_date TIMESTAMP WITH TIME ZONE,
    created_date TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_institution_ror_id ON institution(ror_id);
CREATE INDEX idx_institution_country ON institution(country_code);
CREATE INDEX idx_institution_openalex_id ON institution(openalex_id);

-- 机构替代名称
CREATE TABLE IF NOT EXISTS institution_alternative_name (
    institution_id BIGINT NOT NULL,
    alternative_name_seq SMALLINT NOT NULL,
    alternative_name TEXT NOT NULL,
    PRIMARY KEY (institution_id, alternative_name_seq),
    FOREIGN KEY (institution_id) REFERENCES institution(institution_id)
);

-- 来源（期刊/会议）表
CREATE TABLE IF NOT EXISTS source (
    source_id BIGINT PRIMARY KEY,
    display_name TEXT,
    issn_l VARCHAR(9),
    issn JSONB,
    is_oa BOOLEAN DEFAULT FALSE,
    is_in_doaj BOOLEAN DEFAULT FALSE,
    homepage_url TEXT,
    works_count INTEGER DEFAULT 0,
    cited_by_count INTEGER DEFAULT 0,
    summary_stats JSONB,
    ids JSONB,
    publisher BIGINT,
    abbreviated_title TEXT,
    type TEXT,
    openalex_id VARCHAR(12) NOT NULL,
    mag_id BIGINT,
    wikidata_id VARCHAR(50),
    fatcat_id VARCHAR(50),
    updated_date TIMESTAMP WITH TIME ZONE,
    created_date TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_source_issn_l ON source(issn_l);
CREATE INDEX idx_source_openalex_id ON source(openalex_id);
CREATE INDEX idx_source_publisher ON source(publisher);

-- 出版商表
CREATE TABLE IF NOT EXISTS publisher (
    publisher_id BIGINT PRIMARY KEY,
    display_name TEXT,
    alternate_titles JSONB,
    country_codes JSONB,
    hierarchy_level INTEGER DEFAULT 0,
    parent_publisher BIGINT,
    works_count INTEGER DEFAULT 0,
    cited_by_count INTEGER DEFAULT 0,
    sources_count INTEGER DEFAULT 0,
    ids JSONB,
    updated_date TIMESTAMP WITH TIME ZONE,
    created_date TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_publisher_parent ON publisher(parent_publisher);

-- 资助者表
CREATE TABLE IF NOT EXISTS funder (
    funder_id BIGINT PRIMARY KEY,
    display_name TEXT,
    alternate_names JSONB,
    country_code VARCHAR(2),
    description TEXT,
    homepage_url TEXT,
    ror_id VARCHAR(100),
    openalex_id VARCHAR(12) NOT NULL,
    wikidata_id VARCHAR(50),
    doi VARCHAR(200),
    image_url TEXT,
    image_thumbnail_url TEXT,
    grants_count INTEGER DEFAULT 0,
    works_count INTEGER DEFAULT 0,
    cited_by_count INTEGER DEFAULT 0,
    summary_stats JSONB,
    updated_date TIMESTAMP WITH TIME ZONE,
    created_date TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_funder_ror_id ON funder(ror_id);
CREATE INDEX idx_funder_country ON funder(country_code);

-- 概念表
CREATE TABLE IF NOT EXISTS concept (
    concept_id BIGINT PRIMARY KEY,
    display_name TEXT,
    description TEXT,
    level INTEGER,
    wikidata_id VARCHAR(50),
    openalex_id VARCHAR(12) NOT NULL,
    mag_id BIGINT,
    wikipedia_url TEXT,
    umls JSONB,
    ancestors JSONB,
    related_concepts JSONB,
    works_count INTEGER DEFAULT 0,
    cited_by_count INTEGER DEFAULT 0,
    summary_stats JSONB,
    image_url TEXT,
    image_thumbnail_url TEXT,
    international JSONB,
    updated_date TIMESTAMP WITH TIME ZONE,
    created_date TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_concept_level ON concept(level);
CREATE INDEX idx_concept_openalex_id ON concept(openalex_id);

-- 主题表
CREATE TABLE IF NOT EXISTS topic (
    topic_id VARCHAR(20) PRIMARY KEY,
    display_name TEXT,
    description TEXT,
    keywords JSONB,
    wikidata_id VARCHAR(50),
    openalex_id VARCHAR(20) NOT NULL,
    domain_id VARCHAR(20),
    domain_display_name TEXT,
    field_id VARCHAR(20),
    field_display_name TEXT,
    subfield_id VARCHAR(20),
    subfield_display_name TEXT,
    siblings JSONB,
    works_count INTEGER DEFAULT 0,
    cited_by_count INTEGER DEFAULT 0,
    updated_date TIMESTAMP WITH TIME ZONE,
    created_date TIMESTAMP WITH TIME ZONE
);



CREATE INDEX idx_topic_subfield ON topic(subfield_id);
CREATE INDEX idx_topic_field ON topic(field_id);
CREATE INDEX idx_topic_domain ON topic(domain_id);

-- =============================================================================
-- 著作（核心表）
-- =============================================================================

-- 著作类型
CREATE TABLE IF NOT EXISTS work_type (
    work_type_id SERIAL PRIMARY KEY,
    work_type VARCHAR(50) NOT NULL UNIQUE
);

-- OA状态
CREATE TABLE IF NOT EXISTS oa_status (
    oa_status_id SERIAL PRIMARY KEY,
    oa_status VARCHAR(20) NOT NULL UNIQUE
);

-- DOI注册机构
CREATE TABLE IF NOT EXISTS doi_registration_agency (
    doi_registration_agency_id SERIAL PRIMARY KEY,
    doi_registration_agency VARCHAR(50) NOT NULL UNIQUE
);

-- 著作表
CREATE TABLE IF NOT EXISTS work (
    work_id BIGINT PRIMARY KEY,
    doi VARCHAR(500),
    title TEXT,
    display_name TEXT,
    publication_year SMALLINT,
    publication_date DATE,
    type VARCHAR(50),
    type_crossref VARCHAR(50),
    language VARCHAR(2),
    is_paratext BOOLEAN DEFAULT FALSE,
    is_retracted BOOLEAN DEFAULT FALSE,
    is_oa BOOLEAN DEFAULT FALSE,
    oa_status VARCHAR(20),
    oa_url TEXT,
    open_access JSONB,
    authorships JSONB,
    countries_distinct_count INTEGER DEFAULT 0,
    institutions_distinct_count INTEGER DEFAULT 0,
    corresponding_author_ids JSONB,
    corresponding_institution_ids JSONB,
    apc_list JSONB,
    apc_paid JSONB,
    fwci NUMERIC,
    has_fulltext BOOLEAN DEFAULT FALSE,
    fulltext_origin TEXT,
    cited_by_count INTEGER DEFAULT 0,
    cited_by_percentile_year JSONB,
    biblio JSONB,
    is_authors_truncated BOOLEAN DEFAULT FALSE,
    sustainable_development_goals JSONB,
    keywords JSONB,
    topics JSONB,
    concepts JSONB,
    mesh JSONB,
    locations JSONB,
    best_oa_location JSONB,
    primary_location JSONB,
    referenced_works_count INTEGER DEFAULT 0,
    referenced_works JSONB,
    related_works JSONB,
    counts_by_year JSONB,
    updated_date TIMESTAMP WITH TIME ZONE,
    created_date TIMESTAMP WITH TIME ZONE,
    openalex_id VARCHAR(32) NOT NULL,
    mag_id BIGINT,
    pmid VARCHAR(50),
    pmcid VARCHAR(50),
    arxiv_id VARCHAR(50)
);

CREATE INDEX idx_work_doi ON work(doi);
CREATE INDEX idx_work_publication_year ON work(publication_year);
CREATE INDEX idx_work_type ON work(type);
CREATE INDEX idx_work_oa_status ON work(oa_status);
CREATE INDEX idx_work_cited_by_count ON work(cited_by_count);
CREATE INDEX idx_work_openalex_id ON work(openalex_id);
CREATE INDEX idx_work_mag_id ON work(mag_id);
CREATE INDEX idx_work_pmid ON work(pmid);
CREATE INDEX idx_work_language ON work(language);

-- =============================================================================
-- 关系表
-- =============================================================================

-- 著作-作者关系
CREATE TABLE IF NOT EXISTS work_author (
    work_id BIGINT NOT NULL,
    author_seq SMALLINT NOT NULL,
    author_id BIGINT NOT NULL,
    author_position VARCHAR(20),
    is_corresponding BOOLEAN,
    raw_author_name TEXT,
    institutions JSONB,
    countries JSONB,
    PRIMARY KEY (work_id, author_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (author_id) REFERENCES author(author_id)
);

CREATE INDEX idx_work_author_author_id ON work_author(author_id);

-- 著作-概念关系
CREATE TABLE IF NOT EXISTS work_concept (
    work_id BIGINT NOT NULL,
    concept_seq SMALLINT NOT NULL,
    concept_id BIGINT NOT NULL,
    score NUMERIC,
    PRIMARY KEY (work_id, concept_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (concept_id) REFERENCES concept(concept_id)
);

CREATE INDEX idx_work_concept_concept_id ON work_concept(concept_id);

-- 著作-主题关系
CREATE TABLE IF NOT EXISTS work_topic (
    work_id BIGINT NOT NULL,
    topic_seq SMALLINT NOT NULL,
    topic_id VARCHAR(20) NOT NULL,
    score NUMERIC,
    is_primary BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (work_id, topic_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (topic_id) REFERENCES topic(topic_id)
);

CREATE INDEX idx_work_topic_topic_id ON work_topic(topic_id);

-- 著作-来源位置
CREATE TABLE IF NOT EXISTS work_location (
    work_id BIGINT NOT NULL,
    location_seq SMALLINT NOT NULL,
    source_id BIGINT,
    landing_page_url TEXT,
    pdf_url TEXT,
    is_oa BOOLEAN,
    version VARCHAR(50),
    license VARCHAR(50),
    is_accepted BOOLEAN,
    is_published BOOLEAN,
    PRIMARY KEY (work_id, location_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (source_id) REFERENCES source(source_id)
);

CREATE INDEX idx_work_location_source_id ON work_location(source_id);

-- 引用关系
CREATE TABLE IF NOT EXISTS work_reference (
    work_id BIGINT NOT NULL,
    reference_seq INTEGER NOT NULL,
    cited_work_id BIGINT,
    PRIMARY KEY (work_id, reference_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id)
);

CREATE INDEX idx_work_reference_cited_work_id ON work_reference(cited_work_id);

-- 资助关系
CREATE TABLE IF NOT EXISTS work_grant (
    work_id BIGINT NOT NULL,
    grant_seq SMALLINT NOT NULL,
    funder_id BIGINT,
    award_id TEXT,
    PRIMARY KEY (work_id, grant_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (funder_id) REFERENCES funder(funder_id)
);

CREATE INDEX idx_work_grant_funder_id ON work_grant(funder_id);

-- =============================================================================
-- 文本内容表（可选，数据量很大）
-- =============================================================================

-- 著作标题
CREATE TABLE IF NOT EXISTS work_title (
    work_id BIGINT PRIMARY KEY,
    title TEXT NOT NULL,
    FOREIGN KEY (work_id) REFERENCES work(work_id)
);

-- 著作摘要
CREATE TABLE IF NOT EXISTS work_abstract (
    work_id BIGINT PRIMARY KEY,
    abstract TEXT NOT NULL,
    FOREIGN KEY (work_id) REFERENCES work(work_id)
);

-- =============================================================================
-- 导入日志表
-- =============================================================================

CREATE TABLE IF NOT EXISTS import_log (
    log_id SERIAL PRIMARY KEY,
    entity_type VARCHAR(50) NOT NULL,
    file_name TEXT,
    records_processed BIGINT DEFAULT 0,
    records_inserted BIGINT DEFAULT 0,
    records_skipped BIGINT DEFAULT 0,
    records_failed BIGINT DEFAULT 0,
    start_time TIMESTAMP WITH TIME ZONE,
    end_time TIMESTAMP WITH TIME ZONE,
    status VARCHAR(20) DEFAULT 'running',
    error_message TEXT
);

-- =============================================================================
-- 完成
-- =============================================================================
