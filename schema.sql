-- =============================================================================
-- OpenAlex PostgreSQL Database Schema
-- Based on CWTS OpenAlex Database Structure
-- Adapted for PostgreSQL
<<<<<<< HEAD
-- Complete Implementation
-- =============================================================================

-- =============================================================================
-- Lookup Tables (Normalized Reference Data)
-- =============================================================================

-- Country
CREATE TABLE IF NOT EXISTS country (
    country_iso_alpha2_code CHAR(2) PRIMARY KEY,
    country VARCHAR(50)
);
CREATE INDEX IF NOT EXISTS idx_country_country ON country(country);

-- Work type
CREATE TABLE IF NOT EXISTS work_type (
    work_type_id SERIAL PRIMARY KEY,
    work_type VARCHAR(50) NOT NULL UNIQUE
);

-- OA status
CREATE TABLE IF NOT EXISTS oa_status (
    oa_status_id SERIAL PRIMARY KEY,
    oa_status VARCHAR(20) NOT NULL UNIQUE
);

-- DOI registration agency
CREATE TABLE IF NOT EXISTS doi_registration_agency (
    doi_registration_agency_id SERIAL PRIMARY KEY,
    doi_registration_agency VARCHAR(50) NOT NULL UNIQUE
);

-- APC provenance
CREATE TABLE IF NOT EXISTS apc_provenance (
    apc_provenance_id SERIAL PRIMARY KEY,
    apc_provenance VARCHAR(20) NOT NULL UNIQUE
);

-- Fulltext origin
CREATE TABLE IF NOT EXISTS fulltext_origin (
    fulltext_origin_id SERIAL PRIMARY KEY,
    fulltext_origin VARCHAR(20) NOT NULL UNIQUE
);

-- License
CREATE TABLE IF NOT EXISTS license (
    license_id SERIAL PRIMARY KEY,
    license VARCHAR(60) NOT NULL UNIQUE
);

-- Version
CREATE TABLE IF NOT EXISTS version (
    version_id SERIAL PRIMARY KEY,
    version VARCHAR(50) NOT NULL UNIQUE
);

-- Author position
CREATE TABLE IF NOT EXISTS author_position (
    author_position_id SERIAL PRIMARY KEY,
    author_position VARCHAR(10) NOT NULL UNIQUE
);

-- Insert standard author positions
INSERT INTO author_position (author_position) VALUES ('first'), ('middle'), ('last')
ON CONFLICT (author_position) DO NOTHING;

-- Raw author name
CREATE TABLE IF NOT EXISTS raw_author_name (
    raw_author_name_id SERIAL PRIMARY KEY,
    raw_author_name TEXT NOT NULL UNIQUE
);
CREATE INDEX IF NOT EXISTS idx_raw_author_name_raw_author_name ON raw_author_name(raw_author_name);

-- Raw affiliation string
CREATE TABLE IF NOT EXISTS raw_affiliation_string (
    raw_affiliation_string_id SERIAL PRIMARY KEY,
    raw_affiliation_string TEXT NOT NULL UNIQUE
);
CREATE INDEX IF NOT EXISTS idx_raw_affiliation_string_raw_affiliation_string ON raw_affiliation_string(raw_affiliation_string);

-- Data source (indexed_in)
CREATE TABLE IF NOT EXISTS data_source (
    data_source_id SERIAL PRIMARY KEY,
    data_source VARCHAR(50) NOT NULL UNIQUE
);

-- Keyword
CREATE TABLE IF NOT EXISTS keyword (
    keyword_id SERIAL PRIMARY KEY,
    keyword VARCHAR(200) NOT NULL UNIQUE
);
CREATE INDEX IF NOT EXISTS idx_keyword_keyword ON keyword(keyword);

-- Mesh descriptor
CREATE TABLE IF NOT EXISTS mesh_descriptor (
    mesh_descriptor_ui VARCHAR(10) PRIMARY KEY,
    mesh_descriptor VARCHAR(120) NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_mesh_descriptor_mesh_descriptor ON mesh_descriptor(mesh_descriptor);

-- Mesh qualifier
CREATE TABLE IF NOT EXISTS mesh_qualifier (
    mesh_qualifier_ui VARCHAR(10) PRIMARY KEY,
    mesh_qualifier VARCHAR(40) NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_mesh_qualifier_mesh_qualifier ON mesh_qualifier(mesh_qualifier);

-- Sustainable development goal
CREATE TABLE IF NOT EXISTS sustainable_development_goal (
    sustainable_development_goal_id SMALLINT PRIMARY KEY,
    sustainable_development_goal VARCHAR(50) NOT NULL,
    taxonomy_url VARCHAR(50) NOT NULL
);

-- =============================================================================
-- Hierarchical Taxonomy Tables
-- =============================================================================

-- Domain
CREATE TABLE IF NOT EXISTS domain (
    domain_id SMALLINT PRIMARY KEY,
    domain VARCHAR(120) NOT NULL,
    description VARCHAR(500),
    openalex_id SMALLINT NOT NULL,
    wikidata_id VARCHAR(20),
    wikipedia_url VARCHAR(200),
    updated_date DATE NOT NULL,
    created_date TIMESTAMP WITH TIME ZONE NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_domain_openalex_id ON domain(openalex_id);
CREATE INDEX IF NOT EXISTS idx_domain_wikidata_id ON domain(wikidata_id);

-- Domain alternative name
CREATE TABLE IF NOT EXISTS domain_alternative_name (
    domain_id SMALLINT NOT NULL,
    alternative_name_seq SMALLINT NOT NULL,
    alternative_name VARCHAR(255) NOT NULL,
    PRIMARY KEY (domain_id, alternative_name_seq),
    FOREIGN KEY (domain_id) REFERENCES domain(domain_id)
);

-- Domain sibling
CREATE TABLE IF NOT EXISTS domain_sibling (
    domain_id SMALLINT NOT NULL,
    sibling_domain_seq SMALLINT NOT NULL,
    sibling_domain_id SMALLINT NOT NULL,
    PRIMARY KEY (domain_id, sibling_domain_seq),
    FOREIGN KEY (domain_id) REFERENCES domain(domain_id)
);
CREATE INDEX IF NOT EXISTS idx_domain_sibling_sibling_domain_id ON domain_sibling(sibling_domain_id);

-- Field
CREATE TABLE IF NOT EXISTS field (
    field_id SMALLINT PRIMARY KEY,
    field VARCHAR(120) NOT NULL,
    description VARCHAR(500),
    openalex_id SMALLINT NOT NULL,
    wikidata_id VARCHAR(20),
    wikipedia_url VARCHAR(200),
    domain_id SMALLINT NOT NULL,
    updated_date DATE NOT NULL,
    created_date TIMESTAMP WITH TIME ZONE NOT NULL,
    FOREIGN KEY (domain_id) REFERENCES domain(domain_id)
);
CREATE INDEX IF NOT EXISTS idx_field_openalex_id ON field(openalex_id);
CREATE INDEX IF NOT EXISTS idx_field_wikidata_id ON field(wikidata_id);
CREATE INDEX IF NOT EXISTS idx_field_domain_id ON field(domain_id);

-- Field alternative name
CREATE TABLE IF NOT EXISTS field_alternative_name (
    field_id SMALLINT NOT NULL,
    alternative_name_seq SMALLINT NOT NULL,
    alternative_name VARCHAR(255) NOT NULL,
    PRIMARY KEY (field_id, alternative_name_seq),
    FOREIGN KEY (field_id) REFERENCES field(field_id)
);

-- Field sibling
CREATE TABLE IF NOT EXISTS field_sibling (
    field_id SMALLINT NOT NULL,
    sibling_field_seq SMALLINT NOT NULL,
    sibling_field_id SMALLINT NOT NULL,
    PRIMARY KEY (field_id, sibling_field_seq),
    FOREIGN KEY (field_id) REFERENCES field(field_id)
);
CREATE INDEX IF NOT EXISTS idx_field_sibling_sibling_field_id ON field_sibling(sibling_field_id);

-- Domain field
CREATE TABLE IF NOT EXISTS domain_field (
    domain_id SMALLINT NOT NULL,
    field_seq SMALLINT NOT NULL,
    field_id SMALLINT NOT NULL,
    PRIMARY KEY (domain_id, field_seq),
    FOREIGN KEY (domain_id) REFERENCES domain(domain_id),
    FOREIGN KEY (field_id) REFERENCES field(field_id)
);
CREATE INDEX IF NOT EXISTS idx_domain_field_field_id ON domain_field(field_id);

-- Subfield
CREATE TABLE IF NOT EXISTS subfield (
    subfield_id SMALLINT PRIMARY KEY,
    subfield VARCHAR(120) NOT NULL,
    description VARCHAR(500),
    openalex_id SMALLINT NOT NULL,
    wikidata_id VARCHAR(20),
    wikipedia_url VARCHAR(200),
    domain_id SMALLINT NOT NULL,
    field_id SMALLINT NOT NULL,
    updated_date DATE NOT NULL,
    created_date TIMESTAMP WITH TIME ZONE NOT NULL,
    FOREIGN KEY (domain_id) REFERENCES domain(domain_id),
    FOREIGN KEY (field_id) REFERENCES field(field_id)
);
CREATE INDEX IF NOT EXISTS idx_subfield_openalex_id ON subfield(openalex_id);
CREATE INDEX IF NOT EXISTS idx_subfield_wikidata_id ON subfield(wikidata_id);
CREATE INDEX IF NOT EXISTS idx_subfield_domain_id ON subfield(domain_id);
CREATE INDEX IF NOT EXISTS idx_subfield_field_id ON subfield(field_id);

-- Subfield alternative name
CREATE TABLE IF NOT EXISTS subfield_alternative_name (
    subfield_id SMALLINT NOT NULL,
    alternative_name_seq SMALLINT NOT NULL,
    alternative_name VARCHAR(255) NOT NULL,
    PRIMARY KEY (subfield_id, alternative_name_seq),
    FOREIGN KEY (subfield_id) REFERENCES subfield(subfield_id)
);

-- Subfield sibling
CREATE TABLE IF NOT EXISTS subfield_sibling (
    subfield_id SMALLINT NOT NULL,
    sibling_subfield_seq SMALLINT NOT NULL,
    sibling_subfield_id SMALLINT NOT NULL,
    PRIMARY KEY (subfield_id, sibling_subfield_seq),
    FOREIGN KEY (subfield_id) REFERENCES subfield(subfield_id)
);
CREATE INDEX IF NOT EXISTS idx_subfield_sibling_sibling_subfield_id ON subfield_sibling(sibling_subfield_id);

-- Field subfield
CREATE TABLE IF NOT EXISTS field_subfield (
    field_id SMALLINT NOT NULL,
    subfield_seq SMALLINT NOT NULL,
    subfield_id SMALLINT NOT NULL,
    PRIMARY KEY (field_id, subfield_seq),
    FOREIGN KEY (field_id) REFERENCES field(field_id),
    FOREIGN KEY (subfield_id) REFERENCES subfield(subfield_id)
);
CREATE INDEX IF NOT EXISTS idx_field_subfield_subfield_id ON field_subfield(subfield_id);

-- =============================================================================
-- Base Entity Tables
-- =============================================================================

-- Author
=======
-- =============================================================================

-- 创建数据库（如果不存在）
-- CREATE DATABASE openalex;

-- 使用数据库
-- \c openalex;

-- =============================================================================
-- 基础实体表
-- =============================================================================

-- 作者表
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
<<<<<<< HEAD
CREATE INDEX IF NOT EXISTS idx_author_orcid ON author(orcid);
CREATE INDEX IF NOT EXISTS idx_author_openalex_id ON author(openalex_id);
CREATE INDEX IF NOT EXISTS idx_author_scopus_id ON author(scopus_id);

-- Author alternative name
=======

CREATE INDEX idx_author_orcid ON author(orcid);
CREATE INDEX idx_author_openalex_id ON author(openalex_id);
CREATE INDEX idx_author_scopus_id ON author(scopus_id);

-- 作者替代名称
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
CREATE TABLE IF NOT EXISTS author_alternative_name (
    author_id BIGINT NOT NULL,
    alternative_name_seq SMALLINT NOT NULL,
    alternative_name TEXT NOT NULL,
    PRIMARY KEY (author_id, alternative_name_seq),
    FOREIGN KEY (author_id) REFERENCES author(author_id)
);

<<<<<<< HEAD
-- Institution
=======
-- 机构表
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
<<<<<<< HEAD
CREATE INDEX IF NOT EXISTS idx_institution_ror_id ON institution(ror_id);
CREATE INDEX IF NOT EXISTS idx_institution_country ON institution(country_code);
CREATE INDEX IF NOT EXISTS idx_institution_openalex_id ON institution(openalex_id);

-- Institution alternative name
=======

CREATE INDEX idx_institution_ror_id ON institution(ror_id);
CREATE INDEX idx_institution_country ON institution(country_code);
CREATE INDEX idx_institution_openalex_id ON institution(openalex_id);

-- 机构替代名称
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
CREATE TABLE IF NOT EXISTS institution_alternative_name (
    institution_id BIGINT NOT NULL,
    alternative_name_seq SMALLINT NOT NULL,
    alternative_name TEXT NOT NULL,
    PRIMARY KEY (institution_id, alternative_name_seq),
    FOREIGN KEY (institution_id) REFERENCES institution(institution_id)
);

<<<<<<< HEAD
-- Source
=======
-- 来源（期刊/会议）表
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
<<<<<<< HEAD
    country_code VARCHAR(2),
    apc_usd INTEGER,
    updated_date TIMESTAMP WITH TIME ZONE,
    created_date TIMESTAMP WITH TIME ZONE
);
CREATE INDEX IF NOT EXISTS idx_source_issn_l ON source(issn_l);
CREATE INDEX IF NOT EXISTS idx_source_openalex_id ON source(openalex_id);
CREATE INDEX IF NOT EXISTS idx_source_publisher ON source(publisher);
CREATE INDEX IF NOT EXISTS idx_source_country ON source(country_code);

-- Source ISSN
CREATE TABLE IF NOT EXISTS source_issn (
    source_id BIGINT NOT NULL,
    issn_seq SMALLINT NOT NULL,
    issn VARCHAR(9) NOT NULL,
    PRIMARY KEY (source_id, issn_seq),
    FOREIGN KEY (source_id) REFERENCES source(source_id)
);
CREATE INDEX IF NOT EXISTS idx_source_issn_issn ON source_issn(issn);

-- Source alternative title
CREATE TABLE IF NOT EXISTS source_alternative_title (
    source_id BIGINT NOT NULL,
    alternative_title_seq SMALLINT NOT NULL,
    alternative_title VARCHAR(700) NOT NULL,
    PRIMARY KEY (source_id, alternative_title_seq),
    FOREIGN KEY (source_id) REFERENCES source(source_id)
);

-- Source society
CREATE TABLE IF NOT EXISTS source_society (
    source_id BIGINT NOT NULL,
    society_seq SMALLINT NOT NULL,
    society VARCHAR(500) NOT NULL,
    homepage_url VARCHAR(600),
    PRIMARY KEY (source_id, society_seq),
    FOREIGN KEY (source_id) REFERENCES source(source_id)
);
CREATE INDEX IF NOT EXISTS idx_source_society_society ON source_society(society);

-- Source APC price
CREATE TABLE IF NOT EXISTS source_apc_price (
    source_id BIGINT NOT NULL,
    apc_price_seq SMALLINT NOT NULL,
    apc_price INTEGER NOT NULL,
    currency VARCHAR(3) NOT NULL,
    PRIMARY KEY (source_id, apc_price_seq),
    FOREIGN KEY (source_id) REFERENCES source(source_id)
);
CREATE INDEX IF NOT EXISTS idx_source_apc_price_currency ON source_apc_price(currency);

-- Publisher
=======
    updated_date TIMESTAMP WITH TIME ZONE,
    created_date TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_source_issn_l ON source(issn_l);
CREATE INDEX idx_source_openalex_id ON source(openalex_id);
CREATE INDEX idx_source_publisher ON source(publisher);

-- 出版商表
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
<<<<<<< HEAD
CREATE INDEX IF NOT EXISTS idx_publisher_parent ON publisher(parent_publisher);

-- Funder
=======

CREATE INDEX idx_publisher_parent ON publisher(parent_publisher);

-- 资助者表
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
<<<<<<< HEAD
CREATE INDEX IF NOT EXISTS idx_funder_ror_id ON funder(ror_id);
CREATE INDEX IF NOT EXISTS idx_funder_country ON funder(country_code);

-- Funder alternative name
CREATE TABLE IF NOT EXISTS funder_alternative_name (
    funder_id BIGINT NOT NULL,
    alternative_name_seq SMALLINT NOT NULL,
    alternative_name VARCHAR(300) NOT NULL,
    PRIMARY KEY (funder_id, alternative_name_seq),
    FOREIGN KEY (funder_id) REFERENCES funder(funder_id)
);

-- Concept
=======

CREATE INDEX idx_funder_ror_id ON funder(ror_id);
CREATE INDEX idx_funder_country ON funder(country_code);

-- 概念表
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
<<<<<<< HEAD
CREATE INDEX IF NOT EXISTS idx_concept_level ON concept(level);
CREATE INDEX IF NOT EXISTS idx_concept_openalex_id ON concept(openalex_id);

-- Topic
=======

CREATE INDEX idx_concept_level ON concept(level);
CREATE INDEX idx_concept_openalex_id ON concept(openalex_id);

-- 主题表
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
<<<<<<< HEAD
CREATE INDEX IF NOT EXISTS idx_topic_subfield ON topic(subfield_id);
CREATE INDEX IF NOT EXISTS idx_topic_field ON topic(field_id);
CREATE INDEX IF NOT EXISTS idx_topic_domain ON topic(domain_id);

-- Topic keyword (normalized)
CREATE TABLE IF NOT EXISTS topic_keyword (
    topic_id VARCHAR(20) NOT NULL,
    keyword_seq SMALLINT NOT NULL,
    keyword VARCHAR(100) NOT NULL,
    PRIMARY KEY (topic_id, keyword_seq),
    FOREIGN KEY (topic_id) REFERENCES topic(topic_id)
);

-- Topic sibling
CREATE TABLE IF NOT EXISTS topic_sibling (
    topic_id VARCHAR(20) NOT NULL,
    sibling_topic_seq SMALLINT NOT NULL,
    sibling_topic_id VARCHAR(20) NOT NULL,
    PRIMARY KEY (topic_id, sibling_topic_seq),
    FOREIGN KEY (topic_id) REFERENCES topic(topic_id)
);
CREATE INDEX IF NOT EXISTS idx_topic_sibling_sibling_topic_id ON topic_sibling(sibling_topic_id);

-- Subfield topic
CREATE TABLE IF NOT EXISTS subfield_topic (
    subfield_id SMALLINT NOT NULL,
    topic_seq SMALLINT NOT NULL,
    topic_id VARCHAR(20) NOT NULL,
    PRIMARY KEY (subfield_id, topic_seq),
    FOREIGN KEY (subfield_id) REFERENCES subfield(subfield_id),
    FOREIGN KEY (topic_id) REFERENCES topic(topic_id)
);
CREATE INDEX IF NOT EXISTS idx_subfield_topic_topic_id ON subfield_topic(topic_id);

-- =============================================================================
-- Work (Core Table)
-- =============================================================================

-- Work
=======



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
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
<<<<<<< HEAD
    arxiv_id VARCHAR(50),
    doi_registration_agency VARCHAR(50),
    apc_list_currency VARCHAR(3),
    apc_list_price INTEGER,
    apc_list_price_usd INTEGER,
    apc_list_provenance VARCHAR(20),
    apc_paid_currency VARCHAR(3),
    apc_paid_price INTEGER,
    apc_paid_price_usd INTEGER,
    apc_paid_provenance VARCHAR(20),
    n_refs INTEGER DEFAULT 0,
    n_cits INTEGER DEFAULT 0
);
CREATE INDEX IF NOT EXISTS idx_work_doi ON work(doi);
CREATE INDEX IF NOT EXISTS idx_work_publication_year ON work(publication_year);
CREATE INDEX IF NOT EXISTS idx_work_type ON work(type);
CREATE INDEX IF NOT EXISTS idx_work_oa_status ON work(oa_status);
CREATE INDEX IF NOT EXISTS idx_work_cited_by_count ON work(cited_by_count);
CREATE INDEX IF NOT EXISTS idx_work_openalex_id ON work(openalex_id);
CREATE INDEX IF NOT EXISTS idx_work_mag_id ON work(mag_id);
CREATE INDEX IF NOT EXISTS idx_work_pmid ON work(pmid);
CREATE INDEX IF NOT EXISTS idx_work_language ON work(language);

-- =============================================================================
-- Work Relationship Tables
-- =============================================================================

-- Work author
=======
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
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
CREATE TABLE IF NOT EXISTS work_author (
    work_id BIGINT NOT NULL,
    author_seq SMALLINT NOT NULL,
    author_id BIGINT NOT NULL,
<<<<<<< HEAD
    author_position VARCHAR(10),
=======
    author_position VARCHAR(20),
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
    is_corresponding BOOLEAN,
    raw_author_name TEXT,
    institutions JSONB,
    countries JSONB,
    PRIMARY KEY (work_id, author_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (author_id) REFERENCES author(author_id)
);
<<<<<<< HEAD
CREATE INDEX IF NOT EXISTS idx_work_author_author_id ON work_author(author_id);

-- Work author country
CREATE TABLE IF NOT EXISTS work_author_country (
    work_id BIGINT NOT NULL,
    author_seq SMALLINT NOT NULL,
    country_seq SMALLINT NOT NULL,
    country_iso_alpha2_code CHAR(2) NOT NULL,
    PRIMARY KEY (work_id, author_seq, country_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (country_iso_alpha2_code) REFERENCES country(country_iso_alpha2_code)
);
CREATE INDEX IF NOT EXISTS idx_work_author_country_country ON work_author_country(country_iso_alpha2_code);

-- Work affiliation
CREATE TABLE IF NOT EXISTS work_affiliation (
    work_id BIGINT NOT NULL,
    affiliation_seq SMALLINT NOT NULL,
    raw_affiliation_string_id INTEGER NOT NULL,
    PRIMARY KEY (work_id, affiliation_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (raw_affiliation_string_id) REFERENCES raw_affiliation_string(raw_affiliation_string_id)
);
CREATE INDEX IF NOT EXISTS idx_work_affiliation_raw_affiliation_string_id ON work_affiliation(raw_affiliation_string_id);

-- Work author affiliation
CREATE TABLE IF NOT EXISTS work_author_affiliation (
    work_id BIGINT NOT NULL,
    author_seq SMALLINT NOT NULL,
    affiliation_seq SMALLINT NOT NULL,
    PRIMARY KEY (work_id, author_seq, affiliation_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id)
);

-- Work affiliation institution
CREATE TABLE IF NOT EXISTS work_affiliation_institution (
    work_id BIGINT NOT NULL,
    affiliation_seq SMALLINT NOT NULL,
    institution_seq SMALLINT NOT NULL,
    institution_id BIGINT NOT NULL,
    PRIMARY KEY (work_id, affiliation_seq, institution_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (institution_id) REFERENCES institution(institution_id)
);
CREATE INDEX IF NOT EXISTS idx_work_affiliation_institution_institution_id ON work_affiliation_institution(institution_id);

-- Work concept
=======

CREATE INDEX idx_work_author_author_id ON work_author(author_id);

-- 著作-概念关系
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
CREATE TABLE IF NOT EXISTS work_concept (
    work_id BIGINT NOT NULL,
    concept_seq SMALLINT NOT NULL,
    concept_id BIGINT NOT NULL,
    score NUMERIC,
    PRIMARY KEY (work_id, concept_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (concept_id) REFERENCES concept(concept_id)
);
<<<<<<< HEAD
CREATE INDEX IF NOT EXISTS idx_work_concept_concept_id ON work_concept(concept_id);

-- Work topic
=======

CREATE INDEX idx_work_concept_concept_id ON work_concept(concept_id);

-- 著作-主题关系
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
<<<<<<< HEAD
CREATE INDEX IF NOT EXISTS idx_work_topic_topic_id ON work_topic(topic_id);

-- Work location
=======

CREATE INDEX idx_work_topic_topic_id ON work_topic(topic_id);

-- 著作-来源位置
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
<<<<<<< HEAD
    is_primary_location BOOLEAN DEFAULT FALSE,
    is_best_oa_location BOOLEAN DEFAULT FALSE,
=======
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
    PRIMARY KEY (work_id, location_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (source_id) REFERENCES source(source_id)
);
<<<<<<< HEAD
CREATE INDEX IF NOT EXISTS idx_work_location_source_id ON work_location(source_id);

-- Work reference
=======

CREATE INDEX idx_work_location_source_id ON work_location(source_id);

-- 引用关系
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
CREATE TABLE IF NOT EXISTS work_reference (
    work_id BIGINT NOT NULL,
    reference_seq INTEGER NOT NULL,
    cited_work_id BIGINT,
    PRIMARY KEY (work_id, reference_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id)
);
<<<<<<< HEAD
CREATE INDEX IF NOT EXISTS idx_work_reference_cited_work_id ON work_reference(cited_work_id);

-- Work related
CREATE TABLE IF NOT EXISTS work_related (
    work_id BIGINT NOT NULL,
    related_work_seq SMALLINT NOT NULL,
    related_work_id BIGINT NOT NULL,
    PRIMARY KEY (work_id, related_work_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id)
);
CREATE INDEX IF NOT EXISTS idx_work_related_related_work_id ON work_related(related_work_id);

-- Work grant
=======

CREATE INDEX idx_work_reference_cited_work_id ON work_reference(cited_work_id);

-- 资助关系
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
CREATE TABLE IF NOT EXISTS work_grant (
    work_id BIGINT NOT NULL,
    grant_seq SMALLINT NOT NULL,
    funder_id BIGINT,
    award_id TEXT,
    PRIMARY KEY (work_id, grant_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (funder_id) REFERENCES funder(funder_id)
);
<<<<<<< HEAD
CREATE INDEX IF NOT EXISTS idx_work_grant_funder_id ON work_grant(funder_id);

-- Work keyword
CREATE TABLE IF NOT EXISTS work_keyword (
    work_id BIGINT NOT NULL,
    keyword_seq SMALLINT NOT NULL,
    keyword_id INTEGER NOT NULL,
    score NUMERIC,
    PRIMARY KEY (work_id, keyword_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (keyword_id) REFERENCES keyword(keyword_id)
);
CREATE INDEX IF NOT EXISTS idx_work_keyword_keyword_id ON work_keyword(keyword_id);

-- Work mesh
CREATE TABLE IF NOT EXISTS work_mesh (
    work_id BIGINT NOT NULL,
    mesh_seq SMALLINT NOT NULL,
    mesh_descriptor_ui VARCHAR(10) NOT NULL,
    mesh_qualifier_ui VARCHAR(10),
    is_major_topic BOOLEAN NOT NULL,
    PRIMARY KEY (work_id, mesh_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (mesh_descriptor_ui) REFERENCES mesh_descriptor(mesh_descriptor_ui)
);
CREATE INDEX IF NOT EXISTS idx_work_mesh_descriptor_ui ON work_mesh(mesh_descriptor_ui);
CREATE INDEX IF NOT EXISTS idx_work_mesh_qualifier_ui ON work_mesh(mesh_qualifier_ui);

-- Work sustainable development goal
CREATE TABLE IF NOT EXISTS work_sustainable_development_goal (
    work_id BIGINT NOT NULL,
    sustainable_development_goal_seq SMALLINT NOT NULL,
    sustainable_development_goal_id SMALLINT NOT NULL,
    score NUMERIC NOT NULL,
    PRIMARY KEY (work_id, sustainable_development_goal_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (sustainable_development_goal_id) REFERENCES sustainable_development_goal(sustainable_development_goal_id)
);
CREATE INDEX IF NOT EXISTS idx_work_sdg_sdg_id ON work_sustainable_development_goal(sustainable_development_goal_id);

-- Work data source
CREATE TABLE IF NOT EXISTS work_data_source (
    work_id BIGINT NOT NULL,
    data_source_seq SMALLINT NOT NULL,
    data_source_id INTEGER NOT NULL,
    PRIMARY KEY (work_id, data_source_seq),
    FOREIGN KEY (work_id) REFERENCES work(work_id),
    FOREIGN KEY (data_source_id) REFERENCES data_source(data_source_id)
);
CREATE INDEX IF NOT EXISTS idx_work_data_source_data_source_id ON work_data_source(data_source_id);

-- =============================================================================
-- Inter-entity Relationship Tables
-- =============================================================================

-- Institution funder
CREATE TABLE IF NOT EXISTS institution_funder (
    institution_id BIGINT NOT NULL,
    funder_seq SMALLINT NOT NULL,
    funder_id BIGINT NOT NULL,
    PRIMARY KEY (institution_id, funder_seq),
    FOREIGN KEY (institution_id) REFERENCES institution(institution_id),
    FOREIGN KEY (funder_id) REFERENCES funder(funder_id)
);
CREATE INDEX IF NOT EXISTS idx_institution_funder_funder_id ON institution_funder(funder_id);

-- Institution publisher
CREATE TABLE IF NOT EXISTS institution_publisher (
    institution_id BIGINT NOT NULL,
    publisher_seq SMALLINT NOT NULL,
    publisher_id BIGINT NOT NULL,
    PRIMARY KEY (institution_id, publisher_seq),
    FOREIGN KEY (institution_id) REFERENCES institution(institution_id),
    FOREIGN KEY (publisher_id) REFERENCES publisher(publisher_id)
);
CREATE INDEX IF NOT EXISTS idx_institution_publisher_publisher_id ON institution_publisher(publisher_id);

-- Funder publisher
CREATE TABLE IF NOT EXISTS funder_publisher (
    funder_id BIGINT NOT NULL,
    publisher_seq SMALLINT NOT NULL,
    publisher_id BIGINT NOT NULL,
    PRIMARY KEY (funder_id, publisher_seq),
    FOREIGN KEY (funder_id) REFERENCES funder(funder_id),
    FOREIGN KEY (publisher_id) REFERENCES publisher(publisher_id)
);
CREATE INDEX IF NOT EXISTS idx_funder_publisher_publisher_id ON funder_publisher(publisher_id);

-- =============================================================================
-- Citation Tracking
-- =============================================================================

-- Citation
CREATE TABLE IF NOT EXISTS citation (
    citing_work_id BIGINT NOT NULL,
    reference_seq INTEGER NOT NULL,
    cited_work_id BIGINT NOT NULL,
    pub_year SMALLINT,
    cit_window SMALLINT,
    is_self_cit BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (citing_work_id, reference_seq),
    FOREIGN KEY (citing_work_id) REFERENCES work(work_id),
    FOREIGN KEY (cited_work_id) REFERENCES work(work_id)
);
CREATE INDEX IF NOT EXISTS idx_citation_citing_work_id ON citation(citing_work_id);
CREATE INDEX IF NOT EXISTS idx_citation_cited_work_id ON citation(cited_work_id);

-- =============================================================================
-- Text Content Tables
-- =============================================================================

-- Work title
=======

CREATE INDEX idx_work_grant_funder_id ON work_grant(funder_id);

-- =============================================================================
-- 文本内容表（可选，数据量很大）
-- =============================================================================

-- 著作标题
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
CREATE TABLE IF NOT EXISTS work_title (
    work_id BIGINT PRIMARY KEY,
    title TEXT NOT NULL,
    FOREIGN KEY (work_id) REFERENCES work(work_id)
);

<<<<<<< HEAD
-- Work abstract
=======
-- 著作摘要
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
CREATE TABLE IF NOT EXISTS work_abstract (
    work_id BIGINT PRIMARY KEY,
    abstract TEXT NOT NULL,
    FOREIGN KEY (work_id) REFERENCES work(work_id)
);

-- =============================================================================
<<<<<<< HEAD
-- Aggregated Views
-- =============================================================================

-- Work detail (aggregated view for quick queries)
CREATE TABLE IF NOT EXISTS work_detail (
    work_id BIGINT PRIMARY KEY,
    author_first VARCHAR(1000),
    author_et_al VARCHAR(800),
    institution_first VARCHAR(200),
    institution_et_al VARCHAR(500),
    title VARCHAR(450),
    source VARCHAR(800),
    pub_year SMALLINT,
    volume VARCHAR(150),
    issue VARCHAR(100),
    pages VARCHAR(350),
    doi VARCHAR(330),
    pmid VARCHAR(50),
    work_type VARCHAR(50),
    n_cits INTEGER DEFAULT 0,
    n_self_cits INTEGER DEFAULT 0,
    FOREIGN KEY (work_id) REFERENCES work(work_id)
);
CREATE INDEX IF NOT EXISTS idx_work_detail_doi ON work_detail(doi);
CREATE INDEX IF NOT EXISTS idx_work_detail_pmid ON work_detail(pmid);

-- =============================================================================
-- Import Logging
-- =============================================================================

-- Import log
=======
-- 导入日志表
-- =============================================================================

>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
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
<<<<<<< HEAD
XM|-- Missing Tables from CWTS (Added for Completeness)
VS|-- =============================================================================

-- =============================================================================
-- Concept Related Tables
-- =============================================================================

-- Concept ancestor (hierarchy)
CREATE TABLE IF NOT EXISTS concept_ancestor (
    concept_id BIGINT NOT NULL,
    ancestor_concept_seq SMALLINT NOT NULL,
    ancestor_concept_id BIGINT NOT NULL,
    PRIMARY KEY (concept_id, ancestor_concept_seq),
    FOREIGN KEY (concept_id) REFERENCES concept(concept_id),
    FOREIGN KEY (ancestor_concept_id) REFERENCES concept(concept_id)
);
CREATE INDEX IF NOT EXISTS idx_concept_ancestor_ancestor_concept_id ON concept_ancestor(ancestor_concept_id);

-- Concept related
CREATE TABLE IF NOT EXISTS concept_related (
    concept_id BIGINT NOT NULL,
    related_concept_seq SMALLINT NOT NULL,
    related_concept_id BIGINT NOT NULL,
    score FLOAT NOT NULL,
    PRIMARY KEY (concept_id, related_concept_seq),
    FOREIGN KEY (concept_id) REFERENCES concept(concept_id),
    FOREIGN KEY (related_concept_id) REFERENCES concept(concept_id)
);
CREATE INDEX IF NOT EXISTS idx_concept_related_related_concept_id ON concept_related(related_concept_id);

-- Concept UMLS AUI
CREATE TABLE IF NOT EXISTS concept_umls_aui (
    concept_id BIGINT NOT NULL,
    umls_aui_seq SMALLINT NOT NULL,
    umls_aui VARCHAR(9) NOT NULL,
    PRIMARY KEY (concept_id, umls_aui_seq),
    FOREIGN KEY (concept_id) REFERENCES concept(concept_id)
);
CREATE INDEX IF NOT EXISTS idx_concept_umls_aui_umls_aui ON concept_umls_aui(umls_aui);

-- Concept UMLS CUI
CREATE TABLE IF NOT EXISTS concept_umls_cui (
    concept_id BIGINT NOT NULL,
    umls_cui_seq SMALLINT NOT NULL,
    umls_cui CHAR(8) NOT NULL,
    PRIMARY KEY (concept_id, umls_cui_seq),
    FOREIGN KEY (concept_id) REFERENCES concept(concept_id)
);
CREATE INDEX IF NOT EXISTS idx_concept_umls_cui_umls_cui ON concept_umls_cui(umls_cui);

-- Concept international name
CREATE TABLE IF NOT EXISTS concept_international_name (
    concept_id BIGINT NOT NULL,
    language_code VARCHAR(16) NOT NULL,
    concept_international_name VARCHAR(200) NOT NULL,
    PRIMARY KEY (concept_id, language_code),
    FOREIGN KEY (concept_id) REFERENCES concept(concept_id)
);

-- Concept international description
CREATE TABLE IF NOT EXISTS concept_international_description (
    concept_id BIGINT NOT NULL,
    language_code VARCHAR(16) NOT NULL,
    concept_international_description VARCHAR(800) NOT NULL,
    PRIMARY KEY (concept_id, language_code),
    FOREIGN KEY (concept_id) REFERENCES concept(concept_id)
);

-- =============================================================================
-- Geographic/Institution Related Tables
-- =============================================================================

-- City (from Geonames)
CREATE TABLE IF NOT EXISTS city (
    geonames_city_id INTEGER PRIMARY KEY,
    city VARCHAR(100)
);
CREATE INDEX IF NOT EXISTS idx_city_city ON city(city);

-- Region
CREATE TABLE IF NOT EXISTS region (
    region_id SMALLSERIAL PRIMARY KEY,
    region VARCHAR(50) NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_region_region ON region(region);

-- Institution type
CREATE TABLE IF NOT EXISTS institution_type (
    institution_type_id SMALLSERIAL PRIMARY KEY,
    institution_type VARCHAR(10) NOT NULL
);
TS|CREATE INDEX IF NOT EXISTS idx_institution_type_institution_type ON institution_type(institution_type);

-- Institution relationship type
CREATE TABLE IF NOT EXISTS institution_relationship_type (
    institution_relationship_type_id SMALLSERIAL PRIMARY KEY,
    institution_relationship_type VARCHAR(20) NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_institution_relationship_type_type ON institution_relationship_type(institution_relationship_type);

-- Institution associated (relationships between institutions)
CREATE TABLE IF NOT EXISTS institution_associated (
    institution_id BIGINT NOT NULL,
    associated_institution_seq SMALLINT NOT NULL,
    associated_institution_id BIGINT NOT NULL,
    institution_relationship_type_id SMALLINT NOT NULL,
    PRIMARY KEY (institution_id, associated_institution_seq),
    FOREIGN KEY (institution_id) REFERENCES institution(institution_id),
    FOREIGN KEY (associated_institution_id) REFERENCES institution(institution_id),
    FOREIGN KEY (institution_relationship_type_id) REFERENCES institution_relationship_type(institution_relationship_type_id)
);
CREATE INDEX IF NOT EXISTS idx_institution_associated_associated_id ON institution_associated(associated_institution_id);
CREATE INDEX IF NOT EXISTS idx_institution_associated_type_id ON institution_associated(institution_relationship_type_id);

-- Institution acronym
CREATE TABLE IF NOT EXISTS institution_acronym (
    institution_id BIGINT NOT NULL,
    acronym_seq SMALLINT NOT NULL,
    acronym VARCHAR(70) NOT NULL,
    PRIMARY KEY (institution_id, acronym_seq),
    FOREIGN KEY (institution_id) REFERENCES institution(institution_id)
);

-- Institution international name
CREATE TABLE IF NOT EXISTS institution_international_name (
    institution_id BIGINT NOT NULL,
    language_code VARCHAR(16) NOT NULL,
    institution_international_name VARCHAR(200) NOT NULL,
    PRIMARY KEY (institution_id, language_code),
    FOREIGN KEY (institution_id) REFERENCES institution(institution_id)
);

-- Institution repository
CREATE TABLE IF NOT EXISTS institution_repository (
    institution_id BIGINT NOT NULL,
    repository_seq SMALLINT NOT NULL,
    repository_source_id BIGINT NOT NULL,
    PRIMARY KEY (institution_id, repository_seq),
    FOREIGN KEY (institution_id) REFERENCES institution(institution_id)
);
CREATE INDEX IF NOT EXISTS idx_institution_repository_source_id ON institution_repository(repository_source_id);

-- Institution lineage
CREATE TABLE IF NOT EXISTS institution_lineage (
    institution_id BIGINT NOT NULL,
    lineage_institution_seq SMALLINT NOT NULL,
    lineage_institution_id BIGINT NOT NULL,
    PRIMARY KEY (institution_id, lineage_institution_seq),
    FOREIGN KEY (institution_id) REFERENCES institution(institution_id),
    FOREIGN KEY (lineage_institution_id) REFERENCES institution(institution_id)
);
CREATE INDEX IF NOT EXISTS idx_institution_lineage_lineage_id ON institution_lineage(lineage_institution_id);

-- Author institution
CREATE TABLE IF NOT EXISTS author_institution (
    author_id BIGINT NOT NULL,
    institution_seq SMALLINT NOT NULL,
    institution_id BIGINT NOT NULL,
    PRIMARY KEY (author_id, institution_seq),
    FOREIGN KEY (author_id) REFERENCES author(author_id),
    FOREIGN KEY (institution_id) REFERENCES institution(institution_id)
);
CREATE INDEX IF NOT EXISTS idx_author_institution_institution_id ON author_institution(institution_id);

-- Author institution year
CREATE TABLE IF NOT EXISTS author_institution_year (
    author_id BIGINT NOT NULL,
    institution_seq SMALLINT NOT NULL,
    year_seq SMALLINT NOT NULL,
    year SMALLINT NOT NULL,
    PRIMARY KEY (author_id, institution_seq, year_seq),
    FOREIGN KEY (author_id) REFERENCES author(author_id)
);
CREATE INDEX IF NOT EXISTS idx_author_institution_year_year ON author_institution_year(year);

-- Author last known institution
CREATE TABLE IF NOT EXISTS author_last_known_institution (
    author_id BIGINT NOT NULL,
    last_known_institution_seq SMALLINT NOT NULL,
    last_known_institution_id BIGINT NOT NULL,
    PRIMARY KEY (author_id, last_known_institution_seq),
    FOREIGN KEY (author_id) REFERENCES author(author_id),
    FOREIGN KEY (last_known_institution_id) REFERENCES institution(institution_id)
);
CREATE INDEX IF NOT EXISTS idx_author_last_known_institution_id ON author_last_known_institution(last_known_institution_id);

-- =============================================================================
-- Publisher Related Tables
-- =============================================================================

-- Publisher alternative name
CREATE TABLE IF NOT EXISTS publisher_alternative_name (
    publisher_id BIGINT NOT NULL,
    alternative_name_seq SMALLINT NOT NULL,
    alternative_name VARCHAR(150) NOT NULL,
    PRIMARY KEY (publisher_id, alternative_name_seq),
    FOREIGN KEY (publisher_id) REFERENCES publisher(publisher_id)
);

-- Publisher country
CREATE TABLE IF NOT EXISTS publisher_country (
    publisher_id BIGINT NOT NULL,
    country_seq SMALLINT NOT NULL,
    country_iso_alpha2_code CHAR(2) NOT NULL,
    PRIMARY KEY (publisher_id, country_seq),
    FOREIGN KEY (publisher_id) REFERENCES publisher(publisher_id),
    FOREIGN KEY (country_iso_alpha2_code) REFERENCES country(country_iso_alpha2_code)
);
CREATE INDEX IF NOT EXISTS idx_publisher_country_country_code ON publisher_country(country_iso_alpha2_code);

-- =============================================================================
-- Text Database Table
-- =============================================================================

-- Text data (aggregated titles, abstracts, keywords)
CREATE TABLE IF NOT EXISTS text_data (
    work_id BIGINT PRIMARY KEY,
    title TEXT,
    abstract TEXT,
    keywords TEXT,
    abstract_legacy TEXT,
    FOREIGN KEY (work_id) REFERENCES work(work_id)
);

-- =============================================================================
-- Schema Complete (88 tables total)
=======
-- 完成
>>>>>>> 030c1013a259ed65e7e2208d96ad6e8624cc2bd8
-- =============================================================================
