#!/usr/bin/env python3
"""
政府預算資料遷移至 Supabase 工具

此腳本會讀取 raw-data 目錄下的所有 CSV 檔案，
並將資料匯入到 Supabase 資料庫中對應的資料表。

使用方法：
1. 設定環境變數 SUPABASE_URL 和 SUPABASE_SERVICE_ROLE_KEY
2. 或在 .env 檔案中設定
3. 執行 python migrate_data.py
"""

import os
import sys
import csv
import logging
from pathlib import Path
from typing import Dict, List, Any
from datetime import datetime

import pandas as pd
from supabase import create_client, Client
from dotenv import load_dotenv

# 載入環境變數
load_dotenv()

# 設定日誌
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('migration.log'),
        logging.StreamHandler(sys.stdout)
    ]
)
logger = logging.getLogger(__name__)

class BudgetDataMigrator:
    """政府預算資料遷移工具"""
    
    def __init__(self):
        """初始化 Supabase 客戶端"""
        self.supabase_url = os.getenv('SUPABASE_URL')
        self.supabase_key = os.getenv('SUPABASE_SERVICE_ROLE_KEY')
        
        if not self.supabase_url or not self.supabase_key:
            raise ValueError(
                "請設定環境變數 SUPABASE_URL 和 SUPABASE_SERVICE_ROLE_KEY\n"
                "或在 .env 檔案中設定這些變數"
            )
        
        self.supabase: Client = create_client(self.supabase_url, self.supabase_key)
        self.raw_data_dir = Path("raw-data")
        
        # 定義檔案與資料表的對應關係
        self.file_table_mapping = {
            "中央政府總預算紀錄 - 工作計劃.csv": "central_work_plans",
            "中央政府總預算紀錄 - 業務計劃.csv": "central_business_plans", 
            "中央政府總預算紀錄 - 歲入子目列表.csv": "central_revenue_subcategories",
            "中央政府總預算紀錄 - 歲入細目列表.csv": "central_revenue_details",
            "地方預算資料 - 工作計劃.csv": "local_work_plans",
            "地方預算資料 - 業務計劃.csv": "local_business_plans",
            "地方預算資料 - 歲入子目.csv": "local_revenue_subcategories",
            "地方預算資料 - 歲入細目.csv": "local_revenue_details"
        }
    
    def clean_data_value(self, value: Any, column_name: str = None) -> Any:
        """清理資料值，處理空值和格式"""
        if pd.isna(value) or value == '' or value == 'nan':
            return None
        if isinstance(value, str):
            return value.strip()
        
        # 處理年份欄位，確保為整數
        if column_name == '年' and value is not None:
            try:
                return int(float(value))  # 先轉為 float 再轉為 int，處理 111.0 這種情況
            except (ValueError, TypeError):
                return None
        
        # 處理編號欄位，確保為整數或字串
        if column_name == '編號' and value is not None:
            try:
                # 如果是浮點數，轉為整數再轉為字串
                if isinstance(value, float):
                    return str(int(value))
                return str(value)
            except (ValueError, TypeError):
                return str(value) if value is not None else None
        
        return value
    
    def fix_record_issues(self, record: Dict) -> Dict:
        """修復記錄中的常見問題"""
        fixed_record = record.copy()
        
        # 修復年份問題
        if '年' in fixed_record and fixed_record['年'] is not None:
            try:
                year_value = fixed_record['年']
                if isinstance(year_value, float):
                    fixed_record['年'] = int(year_value)
                elif isinstance(year_value, str):
                    fixed_record['年'] = int(float(year_value))
            except (ValueError, TypeError):
                logger.warning(f"無法修復年份值: {fixed_record['年']}")
                fixed_record['年'] = None
        
        # 修復編號問題
        if '編號' in fixed_record and fixed_record['編號'] is not None:
            try:
                code_value = fixed_record['編號']
                if isinstance(code_value, float):
                    fixed_record['編號'] = str(int(code_value))
                elif not isinstance(code_value, str):
                    fixed_record['編號'] = str(code_value)
            except (ValueError, TypeError):
                logger.warning(f"無法修復編號值: {fixed_record['編號']}")
        
        return fixed_record
    
    def process_csv_file(self, file_path: Path, table_name: str) -> List[Dict]:
        """讀取並處理 CSV 檔案"""
        logger.info(f"正在處理檔案: {file_path}")
        
        try:
            # 使用 pandas 讀取 CSV，自動處理編碼
            df = pd.read_csv(file_path, encoding='utf-8')
            
            # 如果編碼失敗，嘗試其他編碼
        except UnicodeDecodeError:
            try:
                df = pd.read_csv(file_path, encoding='big5')
            except UnicodeDecodeError:
                df = pd.read_csv(file_path, encoding='cp950')
        
        logger.info(f"檔案包含 {len(df)} 筆記錄")
        
        # 清理資料
        processed_data = []
        for _, row in df.iterrows():
            record = {}
            for column, value in row.items():
                record[column] = self.clean_data_value(value, column)
            processed_data.append(record)
        
        return processed_data
    
    def batch_insert_data(self, table_name: str, data: List[Dict], batch_size: int = 1000):
        """批次插入資料到 Supabase"""
        total_records = len(data)
        logger.info(f"開始插入 {total_records} 筆記錄到 {table_name}")
        
        # 先清空資料表
        try:
            # 注意：這會刪除所有資料，請謹慎使用
            result = self.supabase.table(table_name).delete().neq('id', -1).execute()
            logger.info(f"已清空資料表 {table_name}")
        except Exception as e:
            logger.warning(f"清空資料表時發生錯誤: {e}")
        
        # 批次插入
        for i in range(0, total_records, batch_size):
            batch = data[i:i + batch_size]
            try:
                result = self.supabase.table(table_name).insert(batch).execute()
                logger.info(f"成功插入第 {i + 1} 到 {min(i + batch_size, total_records)} 筆記錄")
            except Exception as e:
                logger.error(f"插入資料時發生錯誤: {e}")
                logger.error(f"問題批次: {i + 1} 到 {min(i + batch_size, total_records)}")
                # 嘗試單筆插入來找出問題記錄
                successful_inserts = 0
                for j, record in enumerate(batch):
                    try:
                        self.supabase.table(table_name).insert([record]).execute()
                        successful_inserts += 1
                    except Exception as single_error:
                        logger.error(f"記錄 {i + j + 1} 插入失敗: {single_error}")
                        logger.error(f"問題記錄: {record}")
                        # 嘗試修復常見問題後重試
                        fixed_record = self.fix_record_issues(record)
                        if fixed_record != record:
                            try:
                                self.supabase.table(table_name).insert([fixed_record]).execute()
                                successful_inserts += 1
                                logger.info(f"記錄 {i + j + 1} 修復後成功插入")
                            except Exception as retry_error:
                                logger.error(f"記錄 {i + j + 1} 修復後仍然失敗: {retry_error}")
                
                logger.info(f"批次中成功插入 {successful_inserts}/{len(batch)} 筆記錄")
        
        logger.info(f"完成 {table_name} 資料插入")
    
    def verify_data(self, table_name: str, expected_count: int):
        """驗證資料是否正確插入"""
        try:
            result = self.supabase.table(table_name).select("count", count="exact").execute()
            actual_count = result.count
            logger.info(f"{table_name} 預期筆數: {expected_count}, 實際筆數: {actual_count}")
            
            if actual_count == expected_count:
                logger.info(f"✅ {table_name} 資料驗證通過")
            else:
                logger.warning(f"⚠️ {table_name} 資料筆數不符")
                
        except Exception as e:
            logger.error(f"驗證 {table_name} 時發生錯誤: {e}")
    
    def migrate_all_data(self):
        """遷移所有資料"""
        logger.info("開始政府預算資料遷移")
        logger.info(f"Supabase URL: {self.supabase_url}")
        
        if not self.raw_data_dir.exists():
            logger.error(f"找不到資料目錄: {self.raw_data_dir}")
            return
        
        migration_summary = []
        
        for filename, table_name in self.file_table_mapping.items():
            file_path = self.raw_data_dir / filename
            
            if not file_path.exists():
                logger.warning(f"找不到檔案: {file_path}")
                continue
            
            try:
                # 處理 CSV 檔案
                data = self.process_csv_file(file_path, table_name)
                original_count = len(data)
                
                # 插入資料
                self.batch_insert_data(table_name, data)
                
                # 驗證資料
                self.verify_data(table_name, original_count)
                
                migration_summary.append({
                    'file': filename,
                    'table': table_name,
                    'records': original_count,
                    'status': 'success'
                })
                
            except Exception as e:
                logger.error(f"處理 {filename} 時發生錯誤: {e}")
                migration_summary.append({
                    'file': filename,
                    'table': table_name,
                    'records': 0,
                    'status': 'failed',
                    'error': str(e)
                })
        
        # 輸出遷移摘要
        logger.info("=== 遷移摘要 ===")
        for summary in migration_summary:
            status_icon = "✅" if summary['status'] == 'success' else "❌"
            logger.info(f"{status_icon} {summary['file']} -> {summary['table']}: {summary['records']} 筆記錄")
            if summary['status'] == 'failed':
                logger.error(f"   錯誤: {summary.get('error', '未知錯誤')}")
        
        logger.info("資料遷移完成")


def main():
    """主函數"""
    try:
        migrator = BudgetDataMigrator()
        migrator.migrate_all_data()
    except KeyboardInterrupt:
        logger.info("使用者中斷遷移程序")
    except Exception as e:
        logger.error(f"遷移程序發生錯誤: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
