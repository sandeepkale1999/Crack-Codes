# How can you remove duplicates in pyspark
df_unique = df.dropDuplicates('customer_id', 'order_date') 

# keep only latest records 
from pyspark.sql.window import Window 
from pyspark.sql.functions import row_number, desc
df_unique = df.withColumn('rn' row_number().Window.partitionBy('customer_id', 'order_date').orderBy(col('order_date').desc())) 
    .filter('rn' == 1)

-=======================================================================

# how do you handle null values in pyspark 
#1. drop rows with null values 
df.na.drop() /df.dropna()
#2. replace null with default values 
df.na.fill({'age':0, 'city':'Unknown'}) 
df.fillna({'age':0, 'city':'Unknown'}) 
#3 drop rows with null values
df.na.drop(subset = ['name']) # drop rows if name is Null 
df.na.drop(subset = ['id'])   # drop rows if id is Null

-=======================================================================

