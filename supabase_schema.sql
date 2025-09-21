-- 政府預算資料 Supabase 資料表定義
-- 此腳本定義了所有政府預算相關資料表的結構

-- 1. 中央政府總預算紀錄 - 工作計劃
CREATE TABLE IF NOT EXISTS central_work_plans (
    id BIGSERIAL PRIMARY KEY,
    編號 TEXT,
    主管機關 TEXT,
    業務計劃 TEXT,
    政事別 TEXT,
    機關名 TEXT,
    名稱 TEXT,
    年 INTEGER,
    預算案 TEXT,
    法定預算 TEXT,
    決算 TEXT,
    預算差異 TEXT,
    決算差異 TEXT,
    與去年差異 TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. 中央政府總預算紀錄 - 業務計劃
CREATE TABLE IF NOT EXISTS central_business_plans (
    id BIGSERIAL PRIMARY KEY,
    編號 TEXT,
    主管機關 TEXT,
    政事別 TEXT,
    機關名 TEXT,
    名稱 TEXT,
    年 INTEGER,
    預算案 TEXT,
    法定預算 TEXT,
    決算 TEXT,
    預算差異 TEXT,
    決算差異 TEXT,
    與去年差異 TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. 中央政府總預算紀錄 - 歲入子目列表
CREATE TABLE IF NOT EXISTS central_revenue_subcategories (
    id BIGSERIAL PRIMARY KEY,
    編號 TEXT,
    主管機關 TEXT,
    歲入來源 TEXT,
    機關名 TEXT,
    名稱 TEXT,
    年 INTEGER,
    預算案 TEXT,
    法定預算 TEXT,
    決算 TEXT,
    預算差異 TEXT,
    決算差異 TEXT,
    與去年差異 TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. 中央政府總預算紀錄 - 歲入細目列表
CREATE TABLE IF NOT EXISTS central_revenue_details (
    id BIGSERIAL PRIMARY KEY,
    編號 TEXT,
    主管機關 TEXT,
    機關名 TEXT,
    來源 TEXT,
    子目 TEXT,
    名稱 TEXT,
    年 INTEGER,
    預算案 TEXT,
    法定預算 TEXT,
    決算 TEXT,
    預算差異 TEXT,
    決算差異 TEXT,
    與去年差異 TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 5. 地方預算資料 - 工作計劃
CREATE TABLE IF NOT EXISTS local_work_plans (
    id BIGSERIAL PRIMARY KEY,
    縣市 TEXT,
    編號 TEXT,
    主管機關 TEXT,
    業務計劃 TEXT,
    政事別 TEXT,
    機關名 TEXT,
    名稱 TEXT,
    年 INTEGER,
    預算案 TEXT,
    法定預算 TEXT,
    決算 TEXT,
    預算差異 TEXT,
    決算差異 TEXT,
    與去年差異 TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 6. 地方預算資料 - 業務計劃
CREATE TABLE IF NOT EXISTS local_business_plans (
    id BIGSERIAL PRIMARY KEY,
    縣市 TEXT,
    編號 TEXT,
    主管機關 TEXT,
    政事別 TEXT,
    機關名 TEXT,
    名稱 TEXT,
    年 INTEGER,
    預算案 TEXT,
    法定預算 TEXT,
    決算 TEXT,
    預算差異 TEXT,
    決算差異 TEXT,
    與去年差異 TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 7. 地方預算資料 - 歲入子目
CREATE TABLE IF NOT EXISTS local_revenue_subcategories (
    id BIGSERIAL PRIMARY KEY,
    縣市 TEXT,
    編號 TEXT,
    主管機關 TEXT,
    歲入來源 TEXT,
    機關名 TEXT,
    名稱 TEXT,
    年 INTEGER,
    預算案 TEXT,
    法定預算 TEXT,
    決算 TEXT,
    預算差異 TEXT,
    決算差異 TEXT,
    與去年差異 TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 8. 地方預算資料 - 歲入細目
CREATE TABLE IF NOT EXISTS local_revenue_details (
    id BIGSERIAL PRIMARY KEY,
    縣市 TEXT,
    編號 TEXT,
    主管機關 TEXT,
    機關名 TEXT,
    來源 TEXT,
    子目 TEXT,
    名稱 TEXT,
    年 INTEGER,
    預算案 TEXT,
    法定預算 TEXT,
    決算 TEXT,
    預算差異 TEXT,
    決算差異 TEXT,
    與去年差異 TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 建立索引以提升查詢效能
-- 中央政府索引
CREATE INDEX IF NOT EXISTS idx_central_work_plans_年 ON central_work_plans(年);
CREATE INDEX IF NOT EXISTS idx_central_work_plans_主管機關 ON central_work_plans(主管機關);
CREATE INDEX IF NOT EXISTS idx_central_work_plans_編號 ON central_work_plans(編號);

CREATE INDEX IF NOT EXISTS idx_central_business_plans_年 ON central_business_plans(年);
CREATE INDEX IF NOT EXISTS idx_central_business_plans_主管機關 ON central_business_plans(主管機關);
CREATE INDEX IF NOT EXISTS idx_central_business_plans_編號 ON central_business_plans(編號);

CREATE INDEX IF NOT EXISTS idx_central_revenue_subcategories_年 ON central_revenue_subcategories(年);
CREATE INDEX IF NOT EXISTS idx_central_revenue_subcategories_主管機關 ON central_revenue_subcategories(主管機關);
CREATE INDEX IF NOT EXISTS idx_central_revenue_subcategories_編號 ON central_revenue_subcategories(編號);

CREATE INDEX IF NOT EXISTS idx_central_revenue_details_年 ON central_revenue_details(年);
CREATE INDEX IF NOT EXISTS idx_central_revenue_details_主管機關 ON central_revenue_details(主管機關);
CREATE INDEX IF NOT EXISTS idx_central_revenue_details_編號 ON central_revenue_details(編號);

-- 地方政府索引
CREATE INDEX IF NOT EXISTS idx_local_work_plans_年 ON local_work_plans(年);
CREATE INDEX IF NOT EXISTS idx_local_work_plans_縣市 ON local_work_plans(縣市);
CREATE INDEX IF NOT EXISTS idx_local_work_plans_主管機關 ON local_work_plans(主管機關);
CREATE INDEX IF NOT EXISTS idx_local_work_plans_編號 ON local_work_plans(編號);

CREATE INDEX IF NOT EXISTS idx_local_business_plans_年 ON local_business_plans(年);
CREATE INDEX IF NOT EXISTS idx_local_business_plans_縣市 ON local_business_plans(縣市);
CREATE INDEX IF NOT EXISTS idx_local_business_plans_主管機關 ON local_business_plans(主管機關);
CREATE INDEX IF NOT EXISTS idx_local_business_plans_編號 ON local_business_plans(編號);

CREATE INDEX IF NOT EXISTS idx_local_revenue_subcategories_年 ON local_revenue_subcategories(年);
CREATE INDEX IF NOT EXISTS idx_local_revenue_subcategories_縣市 ON local_revenue_subcategories(縣市);
CREATE INDEX IF NOT EXISTS idx_local_revenue_subcategories_主管機關 ON local_revenue_subcategories(主管機關);
CREATE INDEX IF NOT EXISTS idx_local_revenue_subcategories_編號 ON local_revenue_subcategories(編號);

CREATE INDEX IF NOT EXISTS idx_local_revenue_details_年 ON local_revenue_details(年);
CREATE INDEX IF NOT EXISTS idx_local_revenue_details_縣市 ON local_revenue_details(縣市);
CREATE INDEX IF NOT EXISTS idx_local_revenue_details_主管機關 ON local_revenue_details(主管機關);
CREATE INDEX IF NOT EXISTS idx_local_revenue_details_編號 ON local_revenue_details(編號);
