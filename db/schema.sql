CREATE TABLE season (
    id BIGINT NOT NULL AUTO_INCREMENT,
    season_number INT NOT NULL,
    display_name VARCHAR(255) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    sort_order BIGINT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_season_number UNIQUE (season_number),
    CONSTRAINT chk_season_number_positive CHECK (season_number >= 1),
    CONSTRAINT chk_season_date_order CHECK (end_date IS NULL OR end_date >= start_date)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

CREATE TABLE game_version (
    id BIGINT NOT NULL AUTO_INCREMENT,
    season_id BIGINT NOT NULL,
    major_number TINYINT NOT NULL,
    minor_number TINYINT NOT NULL,
    sort_order BIGINT NOT NULL,
    patch_name VARCHAR(255) NOT NULL,
    applied_at DATETIME NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_game_version_season FOREIGN KEY (season_id) REFERENCES season (id),
    CONSTRAINT uq_game_version_number UNIQUE (season_id, major_number, minor_number),
    CONSTRAINT uq_game_version_sort_order UNIQUE (sort_order),
    CONSTRAINT chk_game_version_major_number CHECK (major_number BETWEEN 0 AND 99),
    CONSTRAINT chk_game_version_minor_number CHECK (minor_number BETWEEN 0 AND 99)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

CREATE TABLE game_version_source (
    id BIGINT NOT NULL AUTO_INCREMENT,
    game_version_id BIGINT NOT NULL,
    source_name VARCHAR(255) NOT NULL,
    url VARCHAR(2048) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_game_version_source_version FOREIGN KEY (game_version_id) REFERENCES game_version (id),
    CONSTRAINT uq_game_version_source_url UNIQUE (game_version_id, url),
    CONSTRAINT chk_game_version_source_name_not_blank CHECK (REGEXP_LIKE(source_name, '[^[:space:]]'))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

CREATE TABLE item (
    id BIGINT NOT NULL AUTO_INCREMENT,
    internal_name VARCHAR(255) COLLATE utf8mb4_0900_as_ci NOT NULL,
    is_search_visible BOOLEAN NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_item_internal_name UNIQUE (internal_name),
    CONSTRAINT chk_item_internal_name_not_blank CHECK (REGEXP_LIKE(internal_name, '[^[:space:]]')),
    CONSTRAINT chk_item_search_visibility CHECK (is_search_visible IN (0, 1))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

CREATE TABLE item_category (
    id BIGINT NOT NULL AUTO_INCREMENT,
    name VARCHAR(255) COLLATE utf8mb4_0900_as_ci NOT NULL,
    parent_id BIGINT,
    sort_order INT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_item_category_parent FOREIGN KEY (parent_id) REFERENCES item_category (id),
    CONSTRAINT uq_item_category_parent_name UNIQUE (parent_id, name),
    UNIQUE INDEX uq_item_category_root_name ((CASE WHEN parent_id IS NULL THEN name ELSE NULL END)),
    CONSTRAINT uq_item_category_sort_order UNIQUE (sort_order),
    CONSTRAINT chk_item_category_name_not_blank CHECK (REGEXP_LIKE(name, '[^[:space:]]'))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

CREATE TABLE item_grade (
    id BIGINT NOT NULL AUTO_INCREMENT,
    name VARCHAR(255) COLLATE utf8mb4_0900_as_ci NOT NULL,
    sort_order INT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_item_grade_name UNIQUE (name),
    CONSTRAINT uq_item_grade_sort_order UNIQUE (sort_order),
    CONSTRAINT chk_item_grade_name_not_blank CHECK (REGEXP_LIKE(name, '[^[:space:]]'))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

CREATE TABLE item_basic_history (
    item_id BIGINT NOT NULL,
    start_version_id BIGINT NOT NULL,
    end_version_id BIGINT,
    display_name VARCHAR(255) NOT NULL,
    image_ref VARCHAR(2048),
    description TEXT,
    stack_limit INT NOT NULL,
    category_id BIGINT NOT NULL,
    grade_id BIGINT NOT NULL,
    is_deleted_in_game BOOLEAN NOT NULL,
    craft_result_quantity INT,
    is_delivery_available BOOLEAN NOT NULL,
    delivery_quantity INT,
    delivery_credit_cost INT,
    PRIMARY KEY (item_id, start_version_id),
    CONSTRAINT fk_item_basic_history_item FOREIGN KEY (item_id) REFERENCES item (id),
    CONSTRAINT fk_item_basic_history_start_version FOREIGN KEY (start_version_id) REFERENCES game_version (id),
    CONSTRAINT fk_item_basic_history_end_version FOREIGN KEY (end_version_id) REFERENCES game_version (id),
    CONSTRAINT fk_item_basic_history_category FOREIGN KEY (category_id) REFERENCES item_category (id),
    CONSTRAINT fk_item_basic_history_grade FOREIGN KEY (grade_id) REFERENCES item_grade (id),
    CONSTRAINT chk_item_basic_history_name_not_blank CHECK (REGEXP_LIKE(display_name, '[^[:space:]]')),
    CONSTRAINT chk_item_basic_history_stack_limit CHECK (stack_limit >= 1),
    CONSTRAINT chk_item_basic_history_game_deletion CHECK (is_deleted_in_game IN (0, 1)),
    CONSTRAINT chk_item_basic_history_craft_quantity CHECK (craft_result_quantity IS NULL OR craft_result_quantity >= 1),
    CONSTRAINT chk_item_basic_history_delivery CHECK (
        (is_delivery_available = 0 AND delivery_quantity IS NULL AND delivery_credit_cost IS NULL)
        OR (
            is_delivery_available = 1
            AND delivery_quantity IS NOT NULL AND delivery_quantity >= 1
            AND delivery_credit_cost IS NOT NULL AND delivery_credit_cost >= 1
        )
    )
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

CREATE TABLE stat_type (
    id BIGINT NOT NULL AUTO_INCREMENT,
    name VARCHAR(255) COLLATE utf8mb4_0900_as_ci NOT NULL,
    sort_order INT NOT NULL,
    is_percent BOOLEAN NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_stat_type_name UNIQUE (name),
    CONSTRAINT uq_stat_type_sort_order UNIQUE (sort_order),
    CONSTRAINT chk_stat_type_name_not_blank CHECK (REGEXP_LIKE(name, '[^[:space:]]')),
    CONSTRAINT chk_stat_type_is_percent CHECK (is_percent IN (0, 1))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

CREATE TABLE item_stat_history (
    item_id BIGINT NOT NULL,
    stat_type_id BIGINT NOT NULL,
    start_version_id BIGINT NOT NULL,
    end_version_id BIGINT,
    stat_value DECIMAL(12,2) NOT NULL,
    is_unique BOOLEAN NOT NULL,
    PRIMARY KEY (item_id, stat_type_id, start_version_id),
    CONSTRAINT fk_item_stat_history_item FOREIGN KEY (item_id) REFERENCES item (id),
    CONSTRAINT fk_item_stat_history_type FOREIGN KEY (stat_type_id) REFERENCES stat_type (id),
    CONSTRAINT fk_item_stat_history_start_version FOREIGN KEY (start_version_id) REFERENCES game_version (id),
    CONSTRAINT fk_item_stat_history_end_version FOREIGN KEY (end_version_id) REFERENCES game_version (id),
    CONSTRAINT chk_item_stat_history_is_unique CHECK (is_unique IN (0, 1))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

CREATE TABLE item_skill_text_history (
    id BIGINT NOT NULL AUTO_INCREMENT,
    item_id BIGINT NOT NULL,
    start_version_id BIGINT NOT NULL,
    end_version_id BIGINT,
    skill_name VARCHAR(255) NOT NULL,
    skill_text TEXT NOT NULL,
    PRIMARY KEY (id),
    INDEX idx_item_skill_text_history_item_start_version (item_id, start_version_id),
    CONSTRAINT fk_item_skill_text_history_item FOREIGN KEY (item_id) REFERENCES item (id),
    CONSTRAINT fk_item_skill_text_history_start_version FOREIGN KEY (start_version_id) REFERENCES game_version (id),
    CONSTRAINT fk_item_skill_text_history_end_version FOREIGN KEY (end_version_id) REFERENCES game_version (id),
    CONSTRAINT chk_item_skill_text_history_name_not_blank CHECK (REGEXP_LIKE(skill_name, '[^[:space:]]')),
    CONSTRAINT chk_item_skill_text_history_text_not_blank CHECK (REGEXP_LIKE(skill_text, '[^[:space:]]'))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

CREATE TABLE item_recipe_history (
    result_item_id BIGINT NOT NULL,
    start_version_id BIGINT NOT NULL,
    end_version_id BIGINT,
    ingredient_1_item_id BIGINT,
    ingredient_2_item_id BIGINT,
    PRIMARY KEY (result_item_id, start_version_id),
    CONSTRAINT fk_item_recipe_history_result FOREIGN KEY (result_item_id) REFERENCES item (id),
    CONSTRAINT fk_item_recipe_history_start_version FOREIGN KEY (start_version_id) REFERENCES game_version (id),
    CONSTRAINT fk_item_recipe_history_end_version FOREIGN KEY (end_version_id) REFERENCES game_version (id),
    CONSTRAINT fk_item_recipe_history_ingredient_1 FOREIGN KEY (ingredient_1_item_id) REFERENCES item (id),
    CONSTRAINT fk_item_recipe_history_ingredient_2 FOREIGN KEY (ingredient_2_item_id) REFERENCES item (id),
    CONSTRAINT chk_item_recipe_history_ingredients CHECK (
        (ingredient_1_item_id IS NULL AND ingredient_2_item_id IS NULL)
        OR (
            ingredient_1_item_id IS NOT NULL
            AND ingredient_2_item_id IS NOT NULL
            AND ingredient_1_item_id <> ingredient_2_item_id
            AND ingredient_1_item_id <> result_item_id
            AND ingredient_2_item_id <> result_item_id
        )
    )
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

CREATE TABLE region (
    id BIGINT NOT NULL AUTO_INCREMENT,
    name VARCHAR(255) COLLATE utf8mb4_0900_as_ci NOT NULL,
    sort_order INT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_region_name UNIQUE (name),
    CONSTRAINT uq_region_sort_order UNIQUE (sort_order),
    CONSTRAINT chk_region_name_not_blank CHECK (REGEXP_LIKE(name, '[^[:space:]]'))
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

CREATE TABLE region_history (
    region_id BIGINT NOT NULL,
    start_version_id BIGINT NOT NULL,
    end_version_id BIGINT,
    PRIMARY KEY (region_id, start_version_id),
    CONSTRAINT fk_region_history_region FOREIGN KEY (region_id) REFERENCES region (id),
    CONSTRAINT fk_region_history_start_version FOREIGN KEY (start_version_id) REFERENCES game_version (id),
    CONSTRAINT fk_region_history_end_version FOREIGN KEY (end_version_id) REFERENCES game_version (id)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;

CREATE TABLE item_acquisition_history (
    id BIGINT NOT NULL AUTO_INCREMENT,
    item_id BIGINT NOT NULL,
    acquisition_method VARCHAR(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    region_id BIGINT,
    start_version_id BIGINT NOT NULL,
    end_version_id BIGINT,
    quantity INT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_item_acquisition_history_item FOREIGN KEY (item_id) REFERENCES item (id),
    CONSTRAINT fk_item_acquisition_history_region FOREIGN KEY (region_id) REFERENCES region (id),
    CONSTRAINT fk_item_acquisition_history_start_version FOREIGN KEY (start_version_id) REFERENCES game_version (id),
    CONSTRAINT fk_item_acquisition_history_end_version FOREIGN KEY (end_version_id) REFERENCES game_version (id),
    CONSTRAINT uq_item_acquisition_history_region_start UNIQUE (item_id, acquisition_method, region_id, start_version_id),
    UNIQUE INDEX uq_item_acquisition_history_all_regions_start (
        item_id,
        acquisition_method,
        start_version_id,
        (CASE WHEN region_id IS NULL THEN 1 ELSE NULL END)
    ),
    CONSTRAINT chk_item_acquisition_history_method CHECK (
        CAST(acquisition_method AS BINARY) IN ('GATHERING', 'CHEST', 'HUNTING')
    ),
    CONSTRAINT chk_item_acquisition_history_chest_region CHECK (acquisition_method <> 'CHEST' OR region_id IS NOT NULL),
    CONSTRAINT chk_item_acquisition_history_quantity CHECK (quantity = -1 OR quantity >= 1)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4;
