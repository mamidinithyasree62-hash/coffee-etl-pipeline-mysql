import pandas as pd
import mysql.connector
import logging
from sqlalchemy import create_engine
import os
from dotenv import load_dotenv
load_dotenv()
logging.basicConfig(level=logging.INFO, format="%(asctime)s - %(levelname)s - %(message)s")
df1=pd.read_csv('index_1.csv')
df2=pd.read_csv('index_2.csv')
df1["source_file"]="index_1"
df2["source_file"]="index_2"
df2["card"]="cash_no_card"
df=pd.concat([df1,df2], ignore_index=True)
logging.info(f"Extracted{len(df)} total rows ({len(df1)} from index_1, {len(df2)} from index_2)")
df.columns=[col.strip().lower().replace(" ","_") for col in df.columns]
before = len(df)
df=df.drop_duplicates()
logging.info(f"Removed {before - len(df)} duplicate rows")
df["date"]=pd.to_datetime(df["date"], errors="coerce").dt.date
df["datetime"]=pd.to_datetime(df["datetime"], format="mixed", errors="coerce")
df["card"]=df["card"].fillna("cash_no_card")
df["money"]=pd.to_numeric(df["money"], errors="coerce")
logging.info(f"Clean row count ready to load: {len(df)}")
db_url = (
    f"mysql+mysqlconnector://{os.getenv('DB_USER')}:{os.getenv('DB_PASSWORD')}"
    f"@{os.getenv('DB_HOST')}:{os.getenv('DB_PORT')}/{os.getenv('DB_NAME')}"
)
engine = create_engine(db_url)
df.to_sql(name="raw_coffee_sales", con=engine, if_exists="replace", index=False)
logging.info(f"Successfully loaded {len(df)} rows into raw_coffee_sales!")

