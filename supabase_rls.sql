-- Row Level Security (RLS) 設定
-- 讓所有預算資料完全公開，任何人都可以讀取，但只有管理員可以寫入

-- 啟用 RLS
ALTER TABLE central_work_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE central_business_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE central_revenue_subcategories ENABLE ROW LEVEL SECURITY;
ALTER TABLE central_revenue_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE local_work_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE local_business_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE local_revenue_subcategories ENABLE ROW LEVEL SECURITY;
ALTER TABLE local_revenue_details ENABLE ROW LEVEL SECURITY;

-- 建立公開讀取政策（所有人都可以讀取）
CREATE POLICY "Public read access" ON central_work_plans FOR SELECT USING (true);
CREATE POLICY "Public read access" ON central_business_plans FOR SELECT USING (true);
CREATE POLICY "Public read access" ON central_revenue_subcategories FOR SELECT USING (true);
CREATE POLICY "Public read access" ON central_revenue_details FOR SELECT USING (true);
CREATE POLICY "Public read access" ON local_work_plans FOR SELECT USING (true);
CREATE POLICY "Public read access" ON local_business_plans FOR SELECT USING (true);
CREATE POLICY "Public read access" ON local_revenue_subcategories FOR SELECT USING (true);
CREATE POLICY "Public read access" ON local_revenue_details FOR SELECT USING (true);

-- 限制寫入權限（只有 service_role 可以寫入）
CREATE POLICY "Service role insert" ON central_work_plans FOR INSERT TO service_role WITH CHECK (true);
CREATE POLICY "Service role update" ON central_work_plans FOR UPDATE TO service_role USING (true);
CREATE POLICY "Service role delete" ON central_work_plans FOR DELETE TO service_role USING (true);

CREATE POLICY "Service role insert" ON central_business_plans FOR INSERT TO service_role WITH CHECK (true);
CREATE POLICY "Service role update" ON central_business_plans FOR UPDATE TO service_role USING (true);
CREATE POLICY "Service role delete" ON central_business_plans FOR DELETE TO service_role USING (true);

CREATE POLICY "Service role insert" ON central_revenue_subcategories FOR INSERT TO service_role WITH CHECK (true);
CREATE POLICY "Service role update" ON central_revenue_subcategories FOR UPDATE TO service_role USING (true);
CREATE POLICY "Service role delete" ON central_revenue_subcategories FOR DELETE TO service_role USING (true);

CREATE POLICY "Service role insert" ON central_revenue_details FOR INSERT TO service_role WITH CHECK (true);
CREATE POLICY "Service role update" ON central_revenue_details FOR UPDATE TO service_role USING (true);
CREATE POLICY "Service role delete" ON central_revenue_details FOR DELETE TO service_role USING (true);

CREATE POLICY "Service role insert" ON local_work_plans FOR INSERT TO service_role WITH CHECK (true);
CREATE POLICY "Service role update" ON local_work_plans FOR UPDATE TO service_role USING (true);
CREATE POLICY "Service role delete" ON local_work_plans FOR DELETE TO service_role USING (true);

CREATE POLICY "Service role insert" ON local_business_plans FOR INSERT TO service_role WITH CHECK (true);
CREATE POLICY "Service role update" ON local_business_plans FOR UPDATE TO service_role USING (true);
CREATE POLICY "Service role delete" ON local_business_plans FOR DELETE TO service_role USING (true);

CREATE POLICY "Service role insert" ON local_revenue_subcategories FOR INSERT TO service_role WITH CHECK (true);
CREATE POLICY "Service role update" ON local_revenue_subcategories FOR UPDATE TO service_role USING (true);
CREATE POLICY "Service role delete" ON local_revenue_subcategories FOR DELETE TO service_role USING (true);

CREATE POLICY "Service role insert" ON local_revenue_details FOR INSERT TO service_role WITH CHECK (true);
CREATE POLICY "Service role update" ON local_revenue_details FOR UPDATE TO service_role USING (true);
CREATE POLICY "Service role delete" ON local_revenue_details FOR DELETE TO service_role USING (true);

-- 設定表格為可匿名存取
GRANT SELECT ON central_work_plans TO anon;
GRANT SELECT ON central_business_plans TO anon;
GRANT SELECT ON central_revenue_subcategories TO anon;
GRANT SELECT ON central_revenue_details TO anon;
GRANT SELECT ON local_work_plans TO anon;
GRANT SELECT ON local_business_plans TO anon;
GRANT SELECT ON local_revenue_subcategories TO anon;
GRANT SELECT ON local_revenue_details TO anon;

GRANT SELECT ON central_work_plans TO authenticated;
GRANT SELECT ON central_business_plans TO authenticated;
GRANT SELECT ON central_revenue_subcategories TO authenticated;
GRANT SELECT ON central_revenue_details TO authenticated;
GRANT SELECT ON local_work_plans TO authenticated;
GRANT SELECT ON local_business_plans TO authenticated;
GRANT SELECT ON local_revenue_subcategories TO authenticated;
GRANT SELECT ON local_revenue_details TO authenticated;
