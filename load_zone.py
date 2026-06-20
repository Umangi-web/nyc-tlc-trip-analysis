import pandas as pd
from sqlalchemy import create_engine

engine = create_engine("postgresql+psycopg2://postgres:admin123@localhost:5432/nyc_tlc")
df = pd.read_csv(r"c:\Users\umang\NYC TLC TRIP RECORD DATA\taxi_zone_lookup.csv")

print(f"shape: {df.shape}")
print(df.tail())

df.to_sql("taxi_zones",con=engine,if_exists="replace",index=False)

print("Done! Taxi zones loaded.")